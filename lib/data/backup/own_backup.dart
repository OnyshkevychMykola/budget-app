import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sqlite3/sqlite3.dart' as s3;

import '../db/app_database.dart';

/// ObrBudget's own backup: a zip with the SQLite file and a `meta.json`.
const kBackupDbEntry = 'obr_budget.sqlite';
const kBackupMetaEntry = 'meta.json';
const kBackupSchema = 2;

class OwnBackupException implements Exception {
  const OwnBackupException(this.message);
  final String message;

  static const notOurs = OwnBackupException('Це не резервна копія ObrBudget.');
  static const newer = OwnBackupException('Резервна копія з новішої версії застосунку.');
  static const damaged = OwnBackupException('Резервна копія пошкоджена.');

  @override
  String toString() => message;
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Writes `ObrBudget_YYYY-MM-DD_HH-mm.obrbackup` into [tmp].
Future<File> exportBackup(AppDatabase db, Directory tmp, {required DateTime now}) async {
  final copy = File('${tmp.path}/export-${now.microsecondsSinceEpoch}.sqlite');
  if (copy.existsSync()) copy.deleteSync();
  // A consistent, compacted snapshot of the live database.
  await db.customStatement('VACUUM INTO ?', [copy.path]);
  try {
    _stripSync(copy);
    final bytes = await copy.readAsBytes();
    final meta = utf8.encode(jsonEncode(
        {'app': 'ObrBudget', 'schema': kBackupSchema, 'created': now.toUtc().toIso8601String()}));
    final archive = Archive()
      ..addFile(ArchiveFile(kBackupMetaEntry, meta.length, meta))
      ..addFile(ArchiveFile(kBackupDbEntry, bytes.length, bytes));
    final name = 'ObrBudget_${now.year}-${_two(now.month)}-${_two(now.day)}_${_two(now.hour)}-${_two(now.minute)}.obrbackup';
    final out = File('${tmp.path}/$name');
    await out.writeAsBytes(ZipEncoder().encode(archive));
    return out;
  } finally {
    if (copy.existsSync()) copy.deleteSync();
  }
}

/// Sync bookkeeping belongs to one phone and one household: never in a backup.
void _stripSync(File copy) {
  final sdb = s3.sqlite3.open(copy.path);
  try {
    final tables = {for (final r in sdb.select("SELECT name FROM sqlite_master WHERE type = 'table'")) r['name']};
    if (tables.contains('cloud_rows')) sdb.execute('DELETE FROM cloud_rows');
    if (tables.contains('settings')) sdb.execute("DELETE FROM settings WHERE key LIKE 'sync.%'");
    sdb.execute('VACUUM');
  } finally {
    sdb.close();
  }
}

/// Validates [bytes] and extracts the database into [tmp]. Throws
/// [OwnBackupException]; nothing outside [tmp] is touched.
Future<File> readOwnBackup(Uint8List bytes, Directory tmp) async {
  final looksLikeZip = bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4B && bytes[2] == 3 && bytes[3] == 4;
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes, verify: true);
  } catch (_) {
    throw looksLikeZip ? OwnBackupException.damaged : OwnBackupException.notOurs;
  }
  final Map meta;
  try {
    final entry = zip.findFile(kBackupMetaEntry);
    if (entry == null) throw OwnBackupException.notOurs;
    final m = jsonDecode(utf8.decode(entry.content));
    if (m is! Map || m['app'] != 'ObrBudget') throw OwnBackupException.notOurs;
    meta = m;
  } on OwnBackupException {
    rethrow;
  } catch (_) {
    throw OwnBackupException.notOurs;
  }
  final schema = meta['schema'];
  if (schema is! int) throw OwnBackupException.damaged;
  if (schema > kBackupSchema) throw OwnBackupException.newer;

  final out = File('${tmp.path}/restore-${DateTime.now().microsecondsSinceEpoch}.sqlite');
  try {
    final entry = zip.findFile(kBackupDbEntry);
    if (entry == null) throw OwnBackupException.damaged;
    await out.writeAsBytes(entry.content);
    final sdb = s3.sqlite3.open(out.path, mode: s3.OpenMode.readOnly);
    try {
      if (sdb.select('PRAGMA quick_check').first.values.first != 'ok') throw OwnBackupException.damaged;
      final tables = {for (final r in sdb.select("SELECT name FROM sqlite_master WHERE type = 'table'")) r['name']};
      if (!tables.containsAll(['accounts', 'txns'])) throw OwnBackupException.damaged;
    } finally {
      sdb.close();
    }
    return out;
  } catch (e) {
    if (out.existsSync()) out.deleteSync();
    if (e is OwnBackupException) rethrow;
    throw OwnBackupException.damaged;
  }
}

/// Replaces every table's rows with those of [source] (a validated backup
/// file) through the open connection, so screens update without a restart.
/// One transaction: on any failure the live data stays as it was.
Future<void> _replaceAllFrom(AppDatabase db, File source) async {
  await db.customStatement('ATTACH DATABASE ? AS bk', [source.path]);
  try {
    final bkTables = {
      for (final r in await db.customSelect("SELECT name FROM bk.sqlite_master WHERE type = 'table'").get())
        r.read<String>('name')
    };
    Future<List<String>> columns(String schema, String table) async => [
          for (final r in await db.customSelect("PRAGMA $schema.table_info('$table')").get()) r.read<String>('name')
        ];
    await db.transaction(() async {
      for (final t in db.allTables) {
        final name = t.actualTableName;
        // This phone's sync bookkeeping stays as it is.
        if (name == 'cloud_rows') continue;
        final keep = name == 'settings' ? " WHERE key NOT LIKE 'sync.%'" : '';
        await db.customStatement('DELETE FROM main."$name"$keep');
        if (!bkTables.contains(name)) continue;
        final bkCols = (await columns('bk', name)).toSet();
        final cols = [for (final c in await columns('main', name)) if (bkCols.contains(c)) '"$c"'].join(', ');
        await db.customStatement('INSERT INTO main."$name" ($cols) SELECT $cols FROM bk."$name"$keep');
      }
    });
  } finally {
    await db.customStatement('DETACH DATABASE bk');
  }
  db.markTablesUpdated(db.allTables);
}

/// Saves the current data to [beforeRestore], then loads [validated].
Future<void> restoreBackup(AppDatabase db, File validated, {required File beforeRestore}) async {
  if (beforeRestore.existsSync()) beforeRestore.deleteSync();
  await db.customStatement('VACUUM INTO ?', [beforeRestore.path]);
  try {
    await _replaceAllFrom(db, validated);
  } catch (_) {
    if (beforeRestore.existsSync()) beforeRestore.deleteSync();
    rethrow;
  }
}

/// Brings back the data saved by the last [restoreBackup].
Future<void> undoRestore(AppDatabase db, {required File beforeRestore}) async {
  await _replaceAllFrom(db, beforeRestore);
  beforeRestore.deleteSync();
}

/// Deletes every row of every table in one transaction.
Future<void> deleteAllData(AppDatabase db) async {
  await db.transaction(() async {
    for (final t in db.allTables) {
      await db.delete(t).go();
    }
  });
}
