import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/balance/balance.dart';
import 'package:obr_budget/core/charts/balance_series.dart';
import 'package:obr_budget/core/charts/buckets.dart';

TxnRec income(String acc, int v, String date) =>
    TxnRec(accountUid: acc, type: 'Income', amountInAccountCurrency: v, amountInDefaultCurrency: v, date: date);
TxnRec expense(String acc, int v, String date) =>
    TxnRec(accountUid: acc, type: 'Expense', amountInAccountCurrency: v, amountInDefaultCurrency: v, date: date);

void main() {
  const accounts = [
    AccountRec(uid: 'card', currencyCode: 'UAH'),
    AccountRec(uid: 'usd', currencyCode: 'USD'),
    AccountRec(uid: 'arch', currencyCode: 'UAH'), // archived: still counted
    AccountRec(uid: 'ign', currencyCode: 'UAH', ignoreInBalance: true),
  ];
  final txns = [
    income('arch', 50000, '2026-01-15'),
    income('ign', 999900, '2026-01-01'),
    expense('card', 20000, '2026-02-05'),
    income('usd', 10000, '2026-02-20'),
  ];
  const transfers = [
    TransferRec(fromAccountUid: null, toAccountUid: 'card', fromAmount: 100000, toAmount: 100000, date: '2026-01-10'),
    TransferRec(fromAccountUid: 'arch', toAccountUid: 'card', fromAmount: 50000, toAmount: 50000, date: '2026-03-01'),
  ];
  double? rate(String c) => c == 'USD' ? 41.5 : null;
  final months = bucketsFor(ChartGrouping.months, DateTime.utc(2026, 3, 15), firstDataDate: '2026-01-01');

  test('month-end totals at today\'s rate; no bars after today', () {
    final bars = balanceBars(months, accounts, txns, transfers, rate, today: '2026-03-15');
    expect(bars, [150000, 545000, 545000, ...List.filled(9, null)]);
    expect([for (final b in months.take(3)) balanceBarDate(b, '2026-03-15')], ['2026-01-31', '2026-02-28', '2026-03-15']);
  });

  test('a currency without a rate is left out and reported', () {
    final missing = <String>{};
    final bars = balanceBars(months, [...accounts, const AccountRec(uid: 'eur', currencyCode: 'EUR')],
        [...txns, income('eur', 1000, '2026-01-02')], transfers, rate,
        today: '2026-03-15', missingRates: missing);
    expect(bars.take(3), [150000, 545000, 545000]);
    expect(missing, {'EUR'});
  });
}
