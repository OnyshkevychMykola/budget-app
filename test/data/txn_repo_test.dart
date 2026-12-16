import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/period.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/categories_repo.dart';
import 'package:obr_budget/data/repo/summary.dart';
import 'package:obr_budget/data/repo/txn_repo.dart';

import '../support/seed.dart';

TxnDraft draft({int amount = 35000, String currency = 'UAH', String account = 'card', String? category = 'cafe',
        String date = '2026-12-07', String comment = ''}) =>
    TxnDraft(
        type: 'Expense',
        accountUid: account,
        categoryUid: category,
        date: date,
        amount: amount,
        currencyCode: currency,
        comment: comment);

void main() {
  late AppDatabase db;
  late TxnRepo txns;
  late CategoriesRepo cats;
  const december = Period('2026-12-01', '2026-12-31');

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    txns = TxnRepo(db, clock: () => DateTime.utc(2026, 12, 7, 12));
    cats = CategoriesRepo(db);
    await seedAccount(db, 'card', 'UAH');
    await seedAccount(db, 'usd', 'USD');
    await seedRate(db, 'USD', 'UAH', 44.5);
    await seedCategory(db, 'cafe', 'Expense');
  });
  tearDown(() => db.close());

  test('create and update change the balance', () async {
    final uid = await txns.create(draft());
    expect((await computeSummary(db)).allBalances['card'], -35000);
    await txns.update(uid, draft(amount: 50000, comment: 'обід'));
    expect((await computeSummary(db)).allBalances['card'], -50000);
    expect((await txns.byUid(uid))!.comment, 'обід');
  });

  test('foreign currency from a UAH account is converted with stored rates', () async {
    final f = await txns.create(draft(amount: 1000, currency: 'USD'));
    final t = (await txns.byUid(f))!;
    expect(t.amountInAccountCurrency, 44500);
    expect(t.accountCurrencyCode, 'UAH');
    expect(t.realCurrencyCode, 'USD');
    expect(t.amountInRealCurrency, 1000);
    expect(t.amountInDefaultCurrency, 44500);
  });

  test('UAH expense from a USD account', () async {
    final f = await txns.create(draft(account: 'usd', amount: 44500));
    final t = (await txns.byUid(f))!;
    expect(t.amountInAccountCurrency, 1000);
    expect(t.accountCurrencyCode, 'USD');
    expect(t.amountInDefaultCurrency, 44500);
  });

  test('missing rate refuses and writes nothing', () async {
    await expectLater(txns.create(draft(currency: 'GBP', amount: 100)),
        throwsA(isA<MissingRateException>().having((e) => e.message, 'message', 'Немає курсу GBP → UAH')));
    expect(await txns.watchBetween(december).first, isEmpty);
  });

  test('non-positive amount is rejected', () async {
    await expectLater(txns.create(draft(amount: 0)), throwsArgumentError);
  });

  test('remove is soft and drops out of lists and balances', () async {
    final a = await txns.create(draft());
    final b = await txns.create(draft(amount: 1000));
    await txns.remove(a);
    expect((await txns.watchBetween(december).first).map((t) => t.uid), [b]);
    expect((await computeSummary(db)).allBalances['card'], -1000);
  });

  test('duplicate copies stored amounts with a new uid and date', () async {
    final f = await txns.create(draft(amount: 1000, currency: 'USD'));
    final d = await txns.duplicate(f, date: '2026-12-08');
    expect(d, isNot(f));
    final c = (await txns.byUid(d))!;
    expect(c.amountInAccountCurrency, 44500);
    expect(c.amountInRealCurrency, 1000);
    expect(c.date, '2026-12-08');
  });

  test('category usage follows create, update and duplicate', () async {
    final f = await txns.create(draft(date: '2026-12-05'));
    expect((await cats.byUid('cafe'))!.lastUse, '2026-12-05');
    expect((await cats.byUid('cafe'))!.useCount, 1);
    await txns.duplicate(f, date: '2026-12-08');
    expect((await cats.byUid('cafe'))!.lastUse, '2026-12-08');
    expect((await cats.byUid('cafe'))!.useCount, 2);
    await txns.update(f, draft(date: '2026-12-01'));
    expect((await cats.byUid('cafe'))!.lastUse, '2026-12-08');
  });

  test('usage counters do not touch the category\'s modified stamp', () async {
    final before = (await cats.byUid('cafe'))!.modified;
    final f = await txns.create(draft());
    await txns.duplicate(f, date: '2026-12-08');
    await txns.update(f, draft(comment: 'x'));
    final c = (await cats.byUid('cafe'))!;
    expect(c.useCount, 2);
    expect(c.lastUse, '2026-12-08');
    expect(c.modified, before, reason: 'counters are local-only and must not win a sync');
  });

  test('changing the category moves the usage count', () async {
    await seedCategory(db, 'house', 'Expense');
    final f = await txns.create(draft());
    await txns.update(f, draft(category: 'house'));
    expect((await cats.byUid('cafe'))!.useCount, 0);
    expect((await cats.byUid('house'))!.useCount, 1);
    await txns.update(f, draft(category: 'house', comment: 'x'));
    expect((await cats.byUid('house'))!.useCount, 1, reason: 'same category: no change');
    await txns.update(f, draft(category: null));
    expect((await cats.byUid('house'))!.useCount, 0);
  });

  test('watchBetween filters and orders newest first', () async {
    await txns.create(draft(date: '2026-12-02'));
    final late = await txns.create(draft(date: '2026-12-06'));
    await txns.create(draft(account: 'usd', amount: 100, currency: 'USD', date: '2026-12-06'));
    final list = await txns.watchBetween(december, accountUid: 'card').first;
    expect(list.first.uid, late);
    expect(list, hasLength(2));
    expect(await txns.watchBetween(december, type: 'Income').first, isEmpty);
    expect(await txns.watchBetween(december, categoryUid: 'cafe').first, hasLength(3));
  });

  test('lastUsedAccountUid follows the newest live transaction', () async {
    expect(await txns.lastUsedAccountUid(), isNull);
    await txns.create(draft(account: 'usd', amount: 100, currency: 'USD', date: '2026-12-01'));
    final late = await txns.create(draft(date: '2026-12-05'));
    expect(await txns.lastUsedAccountUid(), 'card');
    await txns.remove(late);
    expect(await txns.lastUsedAccountUid(), 'usd');
  });

  test('lastUsedAccountUid skips archived and removed accounts', () async {
    await seedAccount(db, 'old', 'UAH', archived: true);
    await txns.create(draft(date: '2026-12-01'));
    await txns.create(draft(account: 'old', date: '2026-12-07'));
    expect(await txns.lastUsedAccountUid(), 'card');
  });

  group('update keeps stored amounts when the money did not change', () {
    Future<String> usdAt41() async {
      await LedgerRates(db).set('USD', 41);
      return txns.create(draft(amount: 1000, currency: 'USD'));
    }

    test('comment-only edit after a rate change', () async {
      final f = await usdAt41();
      await LedgerRates(db).set('USD', 44);
      await txns.update(f, draft(amount: 1000, currency: 'USD', comment: 'таксі'));
      final t = (await txns.byUid(f))!;
      expect(t.amountInAccountCurrency, 41000);
      expect(t.amountInDefaultCurrency, 41000);
      expect(t.comment, 'таксі');
    });

    test('comment-only edit works without any rate', () async {
      final f = await usdAt41();
      await db.delete(db.rates).go();
      await txns.update(f, draft(amount: 1000, currency: 'USD', comment: 'x'));
      expect((await txns.byUid(f))!.amountInAccountCurrency, 41000);
    });

    test('changing the amount re-resolves at the current rate', () async {
      final f = await usdAt41();
      await LedgerRates(db).set('USD', 44);
      await txns.update(f, draft(amount: 2000, currency: 'USD'));
      expect((await txns.byUid(f))!.amountInAccountCurrency, 88000);
    });
  });
}

/// Sets the USD→UAH style rate used by these tests.
class LedgerRates {
  LedgerRates(this.db);
  final AppDatabase db;
  Future<void> set(String code, double v) => db.into(db.rates).insertOnConflictUpdate(
      RatesCompanion.insert(fromCode: code, toCode: 'UAH', value: v, modified: t0, source: 'manual'));
}
