import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'cloud_store.dart';
import 'doc_codec.dart';
import 'synced_tables.dart';

/// What signing in on this phone should do.
enum FirstSignIn {
  /// Cloud empty: this phone's data goes up.
  upload,

  /// This phone empty: the cloud's data comes down.
  download,

  /// Both have data: ask «Об'єднати» / «Замінити даними з хмари».
  choose,

  /// This phone holds another household's data: only replace is allowed.
  replaceOnly,

  /// Already syncing with this household.
  ready,
}

enum FirstSignInChoice { merge, replace }

class SyncResult {
  const SyncResult({required this.pulled, required this.pushed, this.needsPassword = false});
  final int pulled, pushed;

  /// The cloud holds docs this phone cannot decrypt (password changed
  /// elsewhere, or no key yet); nothing was changed.
  final bool needsPassword;
}

class _NeedsPassword implements Exception {
  const _NeedsPassword();
}

const _pulledAtKey = 'sync.pulledAt';
const _householdKey = 'sync.householdId';
const _encKey = 'sync.enc';

/// Two-way, last-writer-wins sync of the synced tables with one household's
/// [CloudStore]. Pull first (so conflicts resolve locally), then push what
/// the cloud does not hold yet.
class SyncEngine {
  SyncEngine(this.db, this.cloud, this.codec, {required this.device, required this.householdId});

  final AppDatabase db;
  final CloudStore cloud;
  final DocCodec codec;
  final String device, householdId;

  Future<String?> _setting(String key) async =>
      (await (db.select(db.settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _set(String key, String value) =>
      db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<bool> _localHasData() async {
    for (final t in syncedTables) {
      final r = await db.customSelect('select 1 from "${t.name}" limit 1').getSingleOrNull();
      if (r != null) return true;
    }
    return false;
  }

  Future<FirstSignIn> inspect() async {
    final stored = await _setting(_householdKey);
    if (stored == householdId) return FirstSignIn.ready;
    final hasData = await _localHasData();
    if (stored != null && hasData) return FirstSignIn.replaceOnly;
    if (await cloud.isEmpty()) return FirstSignIn.upload;
    if (!hasData) return FirstSignIn.download;
    return FirstSignIn.choose;
  }

  /// Starts syncing this phone with the household. [FirstSignInChoice.replace]
  /// drops this phone's synced data first; merge keeps both (newest wins).
  Future<SyncResult> start(FirstSignInChoice choice) async {
    if (choice == FirstSignInChoice.merge && await inspect() == FirstSignIn.replaceOnly) {
      throw StateError('another household: only replace is allowed');
    }
    await db.transaction(() async {
      if (choice == FirstSignInChoice.replace) {
        for (final t in syncedTables.reversed) {
          await db.customUpdate('delete from "${t.name}"', updateKind: UpdateKind.delete);
        }
      }
      await db.delete(db.cloudRows).go();
      await _set(_pulledAtKey, '0');
      await _set(_householdKey, householdId);
    });
    db.markTablesUpdated(db.allTables);
    return sync();
  }

  Future<SyncResult> sync() async {
    // Step 2 starts by re-sending everything encrypted, once per phone.
    if (codec.enc > 0 && await _setting(_encKey) != '${codec.enc}') {
      await db.transaction(() async {
        await db.delete(db.cloudRows).go();
        await _set(_encKey, '${codec.enc}');
      });
    }
    final int pulled;
    try {
      pulled = await _pull();
    } on _NeedsPassword {
      return const SyncResult(pulled: 0, pushed: 0, needsPassword: true);
    }
    final pushed = await _push();
    return SyncResult(pulled: pulled, pushed: pushed);
  }

  /// After a password reset: the cloud is rewritten from this phone with the
  /// current key (the other phone then asks for the new password).
  Future<SyncResult> reupload() async {
    await cloud.clear();
    await db.transaction(() async {
      await db.delete(db.cloudRows).go();
      await _set(_pulledAtKey, '0');
      await _set(_encKey, '${codec.enc}');
      await _set(_householdKey, householdId);
    });
    return SyncResult(pulled: 0, pushed: await _push());
  }

  Map<String, Object?> _decode(CloudDoc d) {
    if (d.enc == 0) return const PlainCodec().decode(d);
    if (d.enc != codec.enc) throw const _NeedsPassword();
    try {
      return codec.decode(d);
    } on Exception {
      throw const _NeedsPassword();
    }
  }

  Future<int> _pull() async {
    var applied = 0;
    var at = int.tryParse(await _setting(_pulledAtKey) ?? '') ?? 0;
    while (true) {
      final page = await cloud.since(at);
      if (page.isEmpty) break;
      final order = {for (var i = 0; i < syncedTables.length; i++) syncedTables[i].name: i};
      final docs = [for (final d in page) if (order.containsKey(d.table)) d]
        ..sort((x, y) => order[x.table]!.compareTo(order[y.table]!));
      await db.transaction(() async {
        for (final d in docs) {
          final t = synced(d.table);
          final local = await t.local(db, d.uid);
          final localModified = local?['modified'] as String?;
          // Decode even rows that lose to the local copy: a stale key must be
          // noticed before this phone pushes anything encrypted with it.
          final row = _decode(d);
          if (localModified == null || d.modified.compareTo(localModified) > 0) {
            await t.apply(db, row);
            applied++;
          }
          // A plaintext doc seen by an encrypting phone stays pending: it goes back encrypted.
          if (d.enc == codec.enc) await markSynced(db, d.table, d.uid, d.modified);
        }
        at = page.last.serverAt!;
        await _set(_pulledAtKey, '$at');
      });
      if (page.length < CloudStore.maxBatch) break;
    }
    return applied;
  }

  Future<int> _push() async {
    final pending = <(String, Map<String, Object?>)>[
      for (final t in syncedTables)
        for (final row in await t.pending(db)) (t.name, row),
    ];
    var pushed = 0;
    for (var i = 0; i < pending.length; i += CloudStore.maxBatch) {
      final batch = pending.sublist(i, (i + CloudStore.maxBatch).clamp(0, pending.length));
      await cloud.put([
        for (final (table, row) in batch)
          CloudDoc(
            table: table,
            uid: row['uid']! as String,
            modified: row['modified']! as String,
            isRemoved: row['is_removed'] == 1,
            enc: codec.enc,
            data: codec.encode(row, table: table, uid: row['uid']! as String),
            device: device,
          ),
      ]);
      // Only after the cloud accepted the batch: a crash before this re-sends it (harmless).
      await db.transaction(() async {
        for (final (table, row) in batch) {
          await markSynced(db, table, row['uid']! as String, row['modified']! as String);
        }
      });
      pushed += batch.length;
    }
    return pushed;
  }
}
