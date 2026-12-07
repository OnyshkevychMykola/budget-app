import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/balance/balance.dart';
import 'package:obr_budget/core/period/period.dart';

TxnRec tx(String acc, String type, int amount,
        {String? cat, String date = '2026-12-07', bool removed = false, int? inBase}) =>
    TxnRec(
      accountUid: acc,
      type: type,
      amountInAccountCurrency: amount,
      amountInDefaultCurrency: inBase ?? amount,
      categoryUid: cat,
      date: date,
      isRemoved: removed,
    );

void main() {
  const a = AccountRec(uid: 'A', currencyCode: 'UAH');
  const b = AccountRec(uid: 'B', currencyCode: 'UAH');
  const c = AccountRec(uid: 'C', currencyCode: 'ct:BTC');

  final txns = [
    tx('A', 'Income', 2500000, cat: 'sal'),
    tx('A', 'Expense', 35000, cat: 'cafe'),
    tx('A', 'Expense', 22000, cat: 'cafe', date: '2026-12-06'),
    tx('A', 'Expense', 99900, cat: 'cafe', removed: true),
  ];
  final transfers = [
    const TransferRec(fromAccountUid: 'A', toAccountUid: 'B', fromAmount: 200000, toAmount: 200000, date: '2026-12-07'),
    const TransferRec(fromAccountUid: null, toAccountUid: 'B', fromAmount: 500000, toAmount: 500000, date: '2026-12-01'),
    const TransferRec(fromAccountUid: null, toAccountUid: 'C', fromAmount: 161, toAmount: 161, date: '2026-12-01'),
    const TransferRec(
        fromAccountUid: 'A', toAccountUid: 'B', fromAmount: 1, toAmount: 1, date: '2026-12-01', isRemoved: true),
  ];

  double rate(String code) => code == 'ct:BTC' ? 3485608 : 1;

  test('account balances include income, expenses, transfers and opening balance', () {
    final bal = accountBalances([a, b, c], txns, transfers);
    expect(bal['A'], 2243000);
    expect(bal['B'], 700000);
    expect(bal['C'], 161);
  });

  test('account with no movement has zero balance', () {
    final bal = accountBalances([a, const AccountRec(uid: 'Z', currencyCode: 'UAH')], [], []);
    expect(bal['Z'], 0);
  });

  test('total in base converts crypto once', () {
    final bal = accountBalances([a, b, c], txns, transfers);
    expect(totalInBase(bal, [a, b, c], 'UAH', rate), 2943561);
  });

  test('total skips ignored and removed accounts', () {
    const cIgnored = AccountRec(uid: 'C', currencyCode: 'ct:BTC', ignoreInBalance: true);
    const bRemoved = AccountRec(uid: 'B', currencyCode: 'UAH', isRemoved: true);
    final bal = accountBalances([a, b, c], txns, transfers);
    expect(totalInBase(bal, [a, b, cIgnored], 'UAH', rate), 2943000);
    expect(totalInBase(bal, [a, bRemoved, c], 'UAH', rate), 2243561);
  });

  test('a currency without a rate is reported, not counted as zero', () {
    const eth = AccountRec(uid: 'E', currencyCode: 'ct:ETH');
    final bal = {'A': 100, 'E': 5};
    final missing = <String>{};
    final total = totalInBase(bal, [a, eth], 'UAH', (c) => c == 'UAH' ? 1 : null, missingRates: missing);
    expect(total, 100);
    expect(missing, {'ct:ETH'});
  });

  test('category totals sum base amounts in period, excluding removed', () {
    final week = periodFor(PeriodKind.week, DateTime(2026, 12, 7));
    final totals = categoryTotals([...txns, tx('A', 'Expense', 500, inBase: 700)], 'Expense', week);
    expect(totals, {'cafe': 35000, '': 700});
  });
}
