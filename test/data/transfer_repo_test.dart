import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/period.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/summary.dart';
import 'package:obr_budget/data/repo/transfer_repo.dart';

import '../support/seed.dart';

TransferDraft tr({String from = 'card', String to = 'usd', int fromAmount = 450000, int toAmount = 10000}) =>
    TransferDraft(
        fromAccountUid: from, toAccountUid: to, fromAmount: fromAmount, toAmount: toAmount, date: '2026-12-07');

void main() {
  late AppDatabase db;
  late TransferRepo repo;
  const december = Period('2026-12-01', '2026-12-31');

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = TransferRepo(db, clock: () => DateTime.utc(2026, 12, 7, 12));
    await seedAccount(db, 'card', 'UAH');
    await seedAccount(db, 'cash', 'UAH');
    await seedAccount(db, 'usd', 'USD');
  });
  tearDown(() => db.close());

  Future<Map<String, int>> balances() async => (await computeSummary(db)).allBalances;

  test('cross-currency transfer moves both balances; update and remove follow', () async {
    final uid = await repo.create(tr());
    expect((await balances())['card'], -450000);
    expect((await balances())['usd'], 10000);
    await repo.update(uid, tr(fromAmount: 900000, toAmount: 20000));
    expect((await balances())['card'], -900000);
    expect((await balances())['usd'], 20000);
    await repo.remove(uid);
    expect((await balances())['card'], 0);
    expect((await balances())['usd'], 0);
    expect(await repo.watchBetween(december).first, isEmpty);
  });

  test('currencies are taken from the accounts', () async {
    final uid = await repo.create(tr());
    final t = (await repo.watchBetween(december).first).single;
    expect(t.uid, uid);
    expect(t.fromCurrencyCode, 'UAH');
    expect(t.toCurrencyCode, 'USD');
  });

  Matcher rejects(String message) =>
      throwsA(isA<TransferValidationException>().having((e) => e.message, 'message', message));

  test('same account is rejected', () async {
    await expectLater(repo.create(tr(to: 'card', toAmount: 450000)), rejects('Виберіть різні рахунки'));
  });

  test('zero or negative amounts are rejected', () async {
    await expectLater(repo.create(tr(fromAmount: 0)), rejects('Сума має бути більшою за нуль'));
    await expectLater(repo.create(tr(toAmount: -1)), rejects('Сума має бути більшою за нуль'));
  });

  test('same currency needs equal amounts', () async {
    await expectLater(repo.create(tr(to: 'cash', fromAmount: 100, toAmount: 200)),
        rejects('Для рахунків в одній валюті суми мають збігатися'));
    expect(await repo.watchBetween(december).first, isEmpty);
  });
}
