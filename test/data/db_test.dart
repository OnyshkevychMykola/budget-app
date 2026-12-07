import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';

const t0 = '2026-12-07T10:00:00.000Z';

AccountsCompanion account(String uid) => AccountsCompanion.insert(
      uid: uid,
      created: t0,
      modified: t0,
      title: 'Головний',
      icon: 'money',
      color: 0xFF9BB38C,
      currencyCode: 'UAH',
    );

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('stores an account and a transaction', () async {
    await db.into(db.accounts).insert(account('a1'));
    await db.into(db.txns).insert(TxnsCompanion.insert(
          uid: 't1',
          created: t0,
          modified: t0,
          type: 'Expense',
          accountUid: 'a1',
          date: '2026-12-07',
          amountInAccountCurrency: 35000,
          accountCurrencyCode: 'UAH',
          amountInDefaultCurrency: 35000,
        ));

    final count = await db.customSelect('select count(*) c from txns').getSingle();
    expect(count.read<int>('c'), 1);

    final a = await db.select(db.accounts).getSingle();
    expect(a.isRemoved, isFalse);
    expect(a.ignoreInBalance, isFalse);
    expect(a.isArchived, isFalse);
    expect(a.position, 0);

    final t = await db.select(db.txns).getSingle();
    expect(t.comment, '');
    expect(t.categoryUid, null);
  });

  test('uid is the primary key', () async {
    await db.into(db.accounts).insert(account('a1'));
    expect(() => db.into(db.accounts).insert(account('a1')), throwsA(isA<Exception>()));
  });

  test('rates are keyed by currency pair', () async {
    await db.into(db.rates).insert(RatesCompanion.insert(
        fromCode: 'USD', toCode: 'UAH', value: 44.5, modified: t0, source: 'import'));
    await db.into(db.rates).insertOnConflictUpdate(RatesCompanion.insert(
        fromCode: 'USD', toCode: 'UAH', value: 45.0, modified: t0, source: 'api'));
    final r = await db.select(db.rates).getSingle();
    expect(r.value, 45.0);
    expect(r.source, 'api');
  });
}
