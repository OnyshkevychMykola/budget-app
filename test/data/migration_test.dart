import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

const _sync = 'uid TEXT NOT NULL PRIMARY KEY, created TEXT NOT NULL, modified TEXT NOT NULL, '
    'is_removed INTEGER NOT NULL DEFAULT 0';

void main() {
  test('v1 database upgrades to v2 keeping data and gaining reminders', () async {
    final dir = Directory.systemTemp.createTempSync('obr_mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/v1.sqlite');

    final raw = sql.sqlite3.open(file.path);
    raw.execute('''
      CREATE TABLE accounts ($_sync, title TEXT NOT NULL, icon TEXT NOT NULL, color INTEGER NOT NULL,
        currency_code TEXT NOT NULL, ignore_in_balance INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0, comment TEXT NULL, position INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE categories ($_sync, type TEXT NOT NULL, title TEXT NOT NULL, icon TEXT NOT NULL,
        color INTEGER NOT NULL, limit_amount INTEGER NULL, position INTEGER NOT NULL DEFAULT 0,
        use_count INTEGER NOT NULL DEFAULT 0, last_use TEXT NULL, is_archived INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE txns ($_sync, type TEXT NOT NULL, account_uid TEXT NOT NULL, category_uid TEXT NULL,
        date TEXT NOT NULL, amount_in_account_currency INTEGER NOT NULL, account_currency_code TEXT NOT NULL,
        amount_in_real_currency INTEGER NULL, real_currency_code TEXT NULL,
        amount_in_default_currency INTEGER NOT NULL, comment TEXT NOT NULL DEFAULT '');
      CREATE TABLE transfers ($_sync, from_account_uid TEXT NULL, to_account_uid TEXT NOT NULL,
        from_amount INTEGER NOT NULL, from_currency_code TEXT NOT NULL, to_amount INTEGER NOT NULL,
        to_currency_code TEXT NOT NULL, date TEXT NOT NULL, comment TEXT NOT NULL DEFAULT '');
      CREATE TABLE rates (from_code TEXT NOT NULL, to_code TEXT NOT NULL, value REAL NOT NULL,
        modified TEXT NOT NULL, source TEXT NOT NULL, PRIMARY KEY (from_code, to_code));
      CREATE TABLE settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
      INSERT INTO accounts (uid, created, modified, title, icon, color, currency_code)
        VALUES ('a1', 't', 't', 'Головний', 'money', 1, 'UAH');
      PRAGMA user_version = 1;
    ''');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);

    final accounts = await db.select(db.accounts).get();
    expect(accounts.map((a) => a.uid), ['a1']);

    await db.into(db.reminders).insert(RemindersCompanion.insert(
          uid: 'r1',
          created: 't',
          modified: 't',
          kind: 'reminding',
          title: 'Оренда',
          type: 'Expense',
          period: 'Month',
          startDate: '2026-12-15',
          time: '09:00',
          addAutomatically: false,
        ));
    final r = await db.select(db.reminders).getSingle();
    expect(r.enabled, isTrue);
    expect(r.comment, '');
    expect(r.amount, isNull);
    // v3: the cloud bookkeeping table exists and starts empty.
    expect(await db.select(db.cloudRows).get(), isEmpty);
  });
}
