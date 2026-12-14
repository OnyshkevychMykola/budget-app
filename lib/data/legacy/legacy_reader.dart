import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'legacy_models.dart';

export 'legacy_models.dart';

const _notBackup = 'Це не схоже на бекап «Трекера бюджету» (.mmbackup).';
const _requiredTables = ['account', 'category', 'transaction', 'transfer', 'sync_link'];

/// Reads a `.mmbackup` of the old app. Extracts into a fresh subfolder of
/// [tempDir] and always removes it. Throws [LegacyBackupException] on
/// anything that is not a readable v1 backup.
Future<LegacyBackup> readLegacyBackup(Uint8List bytes, {required Directory tempDir}) async {
  final work = tempDir.createTempSync('mmbackup');
  Database? db;
  try {
    final archive = _unzip(bytes);
    final meta = archive.findFile('backup_meta');
    final dbEntry = archive.findFile('MyFinance.db');
    if (meta == null || dbEntry == null) throw const LegacyBackupException(_notBackup);

    final version = _metaVersion(meta.content);
    if (version != 1) {
      throw LegacyBackupException('Непідтримувана версія бекапу ($version). Підтримується лише версія 1.');
    }

    final dbFile = File(p.join(work.path, 'MyFinance.db'))..writeAsBytesSync(dbEntry.content);
    try {
      db = sqlite3.open(dbFile.path, mode: OpenMode.readOnly);
      _checkTables(db);
      try {
        return _read(db);
      } on LegacyBackupException {
        rethrow;
      } on SqliteException {
        rethrow;
      } catch (e) {
        // A cast on an unexpected value in some row.
        throw LegacyBackupException('Бекап пошкоджений: $e');
      }
    } on SqliteException {
      throw const LegacyBackupException('Файл бази в бекапі пошкоджений.');
    }
  } finally {
    db?.close();
    if (work.existsSync()) work.deleteSync(recursive: true);
  }
}

/// [readLegacyBackup] on a background isolate. Top-level on purpose: the
/// closure sent to the isolate captures only [bytes] and [tempDirPath].
Future<LegacyBackup> readLegacyBackupOffThread(Uint8List bytes, String tempDirPath) =>
    Isolate.run(() => readLegacyBackup(bytes, tempDir: Directory(tempDirPath)));

Archive _unzip(Uint8List bytes) {
  final start = _indexOfZipSignature(bytes);
  if (start < 0) throw const LegacyBackupException(_notBackup);
  try {
    return ZipDecoder().decodeBytes(Uint8List.sublistView(bytes, start), verify: true);
  } catch (_) {
    throw const LegacyBackupException('Бекап пошкоджений: не вдалося розпакувати архів.');
  }
}

int _indexOfZipSignature(Uint8List b) {
  for (var i = 0; i + 3 < b.length && i < 1024; i++) {
    if (b[i] == 0x50 && b[i + 1] == 0x4B && b[i + 2] == 0x03 && b[i + 3] == 0x04) return i;
  }
  return -1;
}

Object? _metaVersion(List<int> content) {
  try {
    final json = jsonDecode(utf8.decode(content));
    return json is Map ? json['version'] : null;
  } catch (_) {
    throw const LegacyBackupException(_notBackup);
  }
}

void _checkTables(Database db) {
  final present = db.select("select name from sqlite_master where type='table'").map((r) => r['name']).toSet();
  final missing = _requiredTables.where((t) => !present.contains(t)).toList();
  if (missing.isNotEmpty) {
    throw LegacyBackupException('Бекап неповний: немає таблиць ${missing.join(', ')}.');
  }
}

bool _bool(Object? v) => v == 1 || v == true;
int _int(Object? v, [int fallback = 0]) => v is int ? v : (v is num ? v.toInt() : fallback);
int? _intOrNull(Object? v) => v is num ? v.toInt() : null;
String _str(Object? v, [String fallback = '']) => v?.toString() ?? fallback;

final _isoDay = RegExp(r'^\d{4}-\d{2}-\d{2}');

/// `YYYY-MM-DD`, also from `YYYY-MM-DDTHH…` / `YYYY-MM-DD HH…` (the date part
/// is kept as written); anything else is refused.
String? _isoDate(Object? v) {
  final s = _str(v).trim();
  return _isoDay.hasMatch(s) && (s.length == 10 || s[10] == 'T' || s[10] == ' ') ? s.substring(0, 10) : null;
}

/// A deleted row never shows anywhere, so a bad date there falls back to
/// its `created` day instead of blocking the import.
String _date(Object? v, String where, {required Map<String, Object?> row}) {
  final d = _isoDate(v);
  if (d != null) return d;
  if (_bool(row['isRemoved'])) return _isoDate(row['created']) ?? '1970-01-01';
  final s = _str(v).trim();
  throw LegacyBackupException('Бекап пошкоджений: незрозуміла дата «$s» ($where).');
}

/// entityUid -> otherUid for live links of one (entityType, otherType),
/// latest `modified` winning when several are live.
Map<String, String> _links(Database db, String entityType, String otherType) {
  final rows = db.select(
      'select entityUid, otherUid from sync_link '
      'where entityType = ? and otherType = ? and coalesce(isRemoved, 0) = 0 '
      'order by modified asc',
      [entityType, otherType]);
  return {for (final r in rows) r['entityUid'] as String: r['otherUid'] as String};
}

LegacyBackup _read(Database db) {
  final txnAccount = _links(db, 'Transaction', 'Account');
  final txnCategory = _links(db, 'Transaction', 'Category');
  final trFrom = _links(db, 'Transfer', 'FromAccount');
  final trTo = _links(db, 'Transfer', 'ToAccount');

  final accounts = db.select('select * from account').map((r) => LegacyAccount(
        uid: r['uid'] as String,
        created: _str(r['created']),
        modified: _str(r['modified']),
        title: _str(r['title']),
        icon: _str(r['icon'], 'other'),
        color: _int(r['color'], 0xFF9E9E9E),
        currencyCode: _str(r['currencyCode'], 'UAH'),
        ignoreInBalance: _bool(r['ignoreInBalance']),
        isActive: r['isActive'] == null || _bool(r['isActive']),
        isRemoved: _bool(r['isRemoved']),
        isArchived: _bool(r['isArchived']),
        position: _int(r['position']),
        comment: r['comment'] as String?,
      ));

  final categories = db.select('select * from category').map((r) => LegacyCategory(
        uid: r['uid'] as String,
        created: _str(r['created']),
        modified: _str(r['modified']),
        title: _str(r['title']),
        type: _str(r['type'], 'Expense'),
        icon: _str(r['icon'], 'other'),
        color: _int(r['color'], 0xFF9E9E9E),
        useCount: _int(r['useCount']),
        lastUse: r['lastUse'] as String?,
        isRemoved: _bool(r['isRemoved']),
        limitAmount: (r['limitAmount'] is int && r['limitAmount'] != 0) ? r['limitAmount'] as int : null,
        position: _int(r['position']),
        isArchived: _bool(r['isArchived']),
      ));

  final txns = db.select('select * from `transaction`').map((r) {
    final uid = r['uid'] as String;
    return LegacyTxn(
      uid: uid,
      created: _str(r['created']),
      modified: _str(r['modified']),
      type: _str(r['type'], 'Expense'),
      date: _date(r['date'], 'операція $uid', row: r),
      amountInDefaultCurrency: _intOrNull(r['amountInDefaultCurrency']),
      amountInRealCurrency: r['amountInRealCurrency'] as int?,
      realCurrencyCode: r['realCurrencyCode'] as String?,
      amountInAccountCurrency: r['amountInAccountCurrency'] as int?,
      accountCurrencyCode: r['accountCurrencyCode'] as String?,
      comment: _str(r['comment']),
      isRemoved: _bool(r['isRemoved']),
      accountUid: txnAccount[uid],
      categoryUid: txnCategory[uid],
    );
  });

  final transfers = db.select('select * from `transfer`').map((r) {
    final uid = r['uid'] as String;
    return LegacyTransfer(
      uid: uid,
      created: _str(r['created']),
      modified: _str(r['modified']),
      fromAmount: _intOrNull(r['fromAmount']),
      fromCurrencyCode: r['fromCurrencyCode'] as String?,
      toAmount: _intOrNull(r['toAmount']),
      toCurrencyCode: r['toCurrencyCode'] as String?,
      date: _date(r['date'], 'переказ $uid', row: r),
      comment: _str(r['comment']),
      isRemoved: _bool(r['isRemoved']),
      fromAccountUid: trFrom[uid],
      toAccountUid: trTo[uid],
    );
  });

  final tables = db.select("select name from sqlite_master where type='table'").map((r) => r['name']).toSet();
  final rates = tables.contains('rates')
      ? db.select('select fromCurrencyCode, toCurrencyCode, value from rates').map((r) => LegacyRate(
            from: r['fromCurrencyCode'] as String,
            to: r['toCurrencyCode'] as String,
            value: (r['value'] as num).toDouble(),
          ))
      : const <LegacyRate>[];

  var defaultCurrency = 'UAH';
  if (tables.contains('syncable_settings')) {
    final row = db.select("select value from syncable_settings where uid = 'defaultCurrencyCode'");
    if (row.isNotEmpty && row.first['value'] is String) defaultCurrency = row.first['value'] as String;
  }

  final legacyBalances = tables.contains('account_balance')
      ? {
          for (final r in db.select('select uid, value from account_balance'))
            if (r['value'] is num) r['uid'] as String: (r['value'] as num).toInt(),
        }
      : const <String, int>{};

  return LegacyBackup(
    legacyBalances: legacyBalances,
    accounts: accounts.toList(),
    categories: categories.toList(),
    txns: txns.toList(),
    transfers: transfers.toList(),
    rates: rates.toList(),
    defaultCurrency: defaultCurrency,
  );
}
