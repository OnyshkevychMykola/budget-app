import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sqlite3/sqlite3.dart';

class LegacyFixtureOptions {
  const LegacyFixtureOptions({
    this.metaVersion = 1,
    this.corruptZip = false,
    this.dropTransferTable = false,
    this.omitMeta = false,
    this.tweak,
  });

  final int metaVersion;
  final bool corruptZip;
  final bool dropTransferTable;

  /// Zip without `backup_meta`.
  final bool omitMeta;

  /// Runs on the filled legacy database before it is zipped.
  final void Function(Database db)? tweak;
}

/// Legacy DDL, column names verbatim from the old app's backup.
const _ddl = [
  '''CREATE TABLE `account` (`uid` TEXT PRIMARY KEY, `created` TEXT, `modified` TEXT, `title` TEXT,
     `icon` TEXT, `color` INTEGER, `currencyCode` TEXT, `ignoreInBalance` INTEGER, `isActive` INTEGER,
     `isRemoved` INTEGER, `position` INTEGER, comment TEXT, isArchived INTEGER NOT NULL DEFAULT 0,
     isFavorite INTEGER NOT NULL DEFAULT 0)''',
  '''CREATE TABLE category (uid TEXT PRIMARY KEY, created TEXT, modified TEXT, title TEXT, type TEXT,
     icon TEXT, color INTEGER, useCount INTEGER, lastUse TEXT, isRemoved INTEGER, limitAmount INTEGER,
     position INTEGER, isArchived INTEGER NOT NULL DEFAULT 0)''',
  '''CREATE TABLE `transaction` (`uid` TEXT PRIMARY KEY, `created` TEXT, `modified` TEXT, `type` TEXT,
     `amountInDefaultCurrency` INTEGER, `amountInRealCurrency` INTEGER, `realCurrencyCode` TEXT,
     `amountInAccountCurrency` INTEGER, `accountCurrencyCode` TEXT, `date` TEXT, `comment` TEXT,
     `v` INTEGER, `isRemoved` INTEGER)''',
  '''CREATE TABLE `transfer` (`uid` TEXT PRIMARY KEY, `created` TEXT, `modified` TEXT, `fromAmount` INTEGER,
     `fromCurrencyCode` TEXT, `toAmount` INTEGER, `toCurrencyCode` TEXT, `date` TEXT, `comment` TEXT,
     `isRemoved` INTEGER)''',
  '''CREATE TABLE `sync_link` (`entityType` TEXT, `entityUid` TEXT, `otherType` TEXT, `otherUid` TEXT,
     `modified` TEXT, `isRemoved` INTEGER,
     PRIMARY KEY (`entityType`, `entityUid`, `otherType`, `otherUid`))''',
  '''CREATE TABLE rates (fromCurrencyCode TEXT, toCurrencyCode TEXT, modified TEXT, value NUMERIC,
     PRIMARY KEY (fromCurrencyCode, toCurrencyCode))''',
  '''CREATE TABLE syncable_settings (uid TEXT PRIMARY KEY, created TEXT, modified TEXT, value TEXT,
     type TEXT, isRemoved INTEGER)''',
  '''CREATE TABLE reminding (uid TEXT PRIMARY KEY, created TEXT, modified TEXT, title TEXT, text TEXT,
     period TEXT, transactionType TEXT, startDate TEXT, standardUid TEXT, enabled INTEGER,
     isRemoved INTEGER, amount INTEGER, remindingType TEXT, endDate TEXT, addAutomatically INTEGER,
     'time' TEXT, customPeriodData TEXT)''',
];

const _t = '2026-12-01T10:00:00.000000Z';

/// Builds a synthetic `.mmbackup`: zip of `MyFinance.db` + `backup_meta`,
/// prefixed with the 8 bytes the old app writes (0x08 × 8).
Uint8List buildLegacyBackup({LegacyFixtureOptions opts = const LegacyFixtureOptions()}) {
  final dir = Directory.systemTemp.createTempSync('legacy_fixture');
  try {
    final dbFile = File('${dir.path}/MyFinance.db');
    final db = sqlite3.open(dbFile.path);
    for (final s in _ddl) {
      if (opts.dropTransferTable && s.contains('`transfer`')) continue;
      db.execute(s);
    }
    _fill(db, withTransfers: !opts.dropTransferTable);
    opts.tweak?.call(db);
    db.close();

    final meta = utf8.encode(jsonEncode({'version': opts.metaVersion, 'hash': 'x'}));
    final archive = Archive()..addFile(ArchiveFile.bytes('MyFinance.db', dbFile.readAsBytesSync()));
    if (!opts.omitMeta) archive.addFile(ArchiveFile.bytes('backup_meta', meta));
    var zip = Uint8List.fromList(ZipEncoder().encode(archive));
    if (opts.corruptZip) zip = Uint8List.sublistView(zip, 0, zip.length ~/ 2);
    return Uint8List.fromList([...List.filled(8, 0x08), ...zip]);
  } finally {
    dir.deleteSync(recursive: true);
  }
}

void _fill(Database db, {required bool withTransfers}) {
  void account(String uid, String title, String icon, String cur, {int removed = 0}) => db.execute(
      'INSERT INTO account (uid, created, modified, title, icon, color, currencyCode, ignoreInBalance, '
      'isActive, isRemoved, position, comment) VALUES (?,?,?,?,?,?,?,0,1,?,-1,NULL)',
      [uid, _t, _t, title, icon, 4288394894, cur, removed]);
  account('main', 'Головний', 'cash', 'UAH');
  account('usd1', 'Долари', 'dollar', 'USD');
  account('btc1', 'Біткоїн', 'bitcoin', 'ct:BTC');
  account('card', 'Картка', 'payment', 'UAH');
  account('old', 'Старий', 'cash', 'UAH', removed: 1);

  void category(String uid, String type, String title, String icon) => db.execute(
      'INSERT INTO category (uid, created, modified, title, type, icon, color, useCount, lastUse, '
      'isRemoved, limitAmount, position) VALUES (?,?,?,?,?,?,?,0,NULL,0,0,-1)',
      [uid, _t, _t, title, type, icon, 4292562311]);
  category('DefaultEducation', 'Expense', 'Освіта', 'education');
  category('cafe1', 'Expense', 'Кафе', 'cafe');
  category('sal1', 'Income', 'Зарплата', 'money');

  void txn(String uid, String type, {int? inAcc, String? accCur, int? inReal, String? realCur,
          required int inDef, int removed = 0}) =>
      db.execute(
          'INSERT INTO `transaction` (uid, created, modified, type, amountInDefaultCurrency, '
          'amountInRealCurrency, realCurrencyCode, amountInAccountCurrency, accountCurrencyCode, date, '
          'comment, v, isRemoved) VALUES (?,?,?,?,?,?,?,?,?,?,?,2,?)',
          [uid, _t, _t, type, inDef, inReal, realCur, inAcc, accCur, '2026-12-01', '', removed]);
  txn('salTx', 'Income', inAcc: 2500000, accCur: 'UAH', inDef: 2500000);
  txn('cafeTx', 'Expense', inAcc: 35000, accCur: 'UAH', inDef: 35000);
  txn('removedTx', 'Expense', inAcc: 99900, accCur: 'UAH', inDef: 99900, removed: 1);
  // Stored the way 90 real USD/EUR/GBP rows are: account columns NULL.
  txn('usdTx', 'Expense', inReal: 2000, realCur: 'USD', inDef: 8909);
  txn('orphan', 'Expense', inAcc: 500, accCur: 'UAH', inDef: 500);

  void link(String et, String eu, String ot, String ou, {int removed = 0}) => db.execute(
      'INSERT INTO sync_link VALUES (?,?,?,?,?,?)', [et, eu, ot, ou, _t, removed]);
  link('Transaction', 'salTx', 'Account', 'main');
  link('Transaction', 'salTx', 'Category', 'sal1');
  link('Transaction', 'cafeTx', 'Account', 'main');
  link('Transaction', 'cafeTx', 'Category', 'cafe1');
  link('Transaction', 'removedTx', 'Account', 'main');
  link('Transaction', 'removedTx', 'Category', 'cafe1');
  link('Transaction', 'usdTx', 'Account', 'usd1');
  link('Transaction', 'usdTx', 'Category', 'cafe1');
  link('Transaction', 'orphan', 'Account', 'main', removed: 1);
  link('Transaction', 'orphan', 'Category', 'cafe1');

  if (withTransfers) {
    void transfer(String uid, int fromAmt, String fromCur, int? toAmt, String? toCur) => db.execute(
        'INSERT INTO `transfer` VALUES (?,?,?,?,?,?,?,?,?,0)',
        [uid, _t, _t, fromAmt, fromCur, toAmt, toCur, '2026-12-01', '']);
    transfer('trUsd', 450000, 'UAH', 10000, 'USD');
    transfer('trBtc', 638, 'UAH', 161, 'ct:BTC');
    link('Transfer', 'trUsd', 'FromAccount', 'main');
    link('Transfer', 'trUsd', 'ToAccount', 'usd1');
    link('Transfer', 'trBtc', 'FromAccount', 'main');
    link('Transfer', 'trBtc', 'ToAccount', 'btc1');
    // Same-currency transfers store only the sender side (21 real rows).
    transfer('trSame', 100000, 'UAH', null, null);
    link('Transfer', 'trSame', 'FromAccount', 'main');
    link('Transfer', 'trSame', 'ToAccount', 'card');
  }

  // The old app's cached balances (what its Accounts screen shows).
  db.execute('CREATE TABLE `account_balance` (`uid` TEXT PRIMARY KEY, `value` INTEGER)');
  for (final (uid, v) in [('main', 1914362), ('usd1', 8000), ('btc1', 161), ('card', 100000), ('old', 0)]) {
    db.execute('INSERT INTO account_balance VALUES (?,?)', [uid, v]);
  }

  db.execute('INSERT INTO rates VALUES (?,?,?,?)', ['USD', 'UAH', _t, 44.547398431931576]);
  db.execute('INSERT INTO rates VALUES (?,?,?,?)', ['ct:BTC', 'UAH', _t, 3485608]);
  db.execute("INSERT INTO syncable_settings VALUES ('defaultCurrencyCode', ?, ?, 'UAH', 'string', 0)", [_t, _t]);
}
