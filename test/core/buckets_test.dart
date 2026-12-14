import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/balance/balance.dart';
import 'package:obr_budget/core/charts/buckets.dart';
import 'package:obr_budget/core/period/period.dart';

TxnRec txn(String type, int amount, String date, {String? cat, bool removed = false}) => TxnRec(
      accountUid: 'a',
      type: type,
      amountInAccountCurrency: amount * 3,
      amountInDefaultCurrency: amount,
      categoryUid: cat,
      date: date,
      isRemoved: removed,
    );

void main() {
  final anchor = DateTime(2026, 12, 7);

  test('months of 2026', () {
    final b = bucketsFor(ChartGrouping.months, anchor, firstDataDate: '2023-07-07');
    expect(b.length, 12);
    expect(b.first.period, const Period('2026-01-01', '2026-01-31'));
    expect(b.last.period, const Period('2026-12-01', '2026-12-31'));
    expect(b.map((x) => x.label).join(' '), 'січ лют бер кві тра чер лип сер вер жов лис гру');
    expect(b.first.sublabel, isNull);
  });

  test('weeks of December 2026', () {
    final b = bucketsFor(ChartGrouping.weeks, anchor, firstDataDate: '2023-07-07');
    expect(b.length, 5);
    expect(b.first.period, const Period('2026-11-30', '2026-12-06'));
    expect(b.last.period, const Period('2026-12-28', '2027-01-03'));
    expect(b.first.label, '30–6');
    expect(b[1].label, '7–13');
    expect(b.first.sublabel, 'груд.');
  });

  test('days of the anchor week', () {
    final b = bucketsFor(ChartGrouping.days, anchor, firstDataDate: '2023-07-07');
    expect(b.length, 7);
    expect(b.first.period, const Period('2026-12-07', '2026-12-07'));
    expect(b.first.label, '7');
    expect(b.map((x) => x.sublabel).join(' '), 'пн вт ср чт пт сб нд');
    expect(b.last.label, '13');
  });

  test('years from first data year to anchor year', () {
    final b = bucketsFor(ChartGrouping.years, anchor, firstDataDate: '2023-07-07');
    expect(b.map((x) => x.label).toList(), ['2023', '2024', '2025', '2026']);
    expect(b.first.period, const Period('2023-01-01', '2023-12-31'));
  });

  test('titles', () {
    expect(bucketsTitle(ChartGrouping.months, anchor), '2026');
    expect(bucketsTitle(ChartGrouping.weeks, anchor), 'Грудень 2026');
    expect(bucketsTitle(ChartGrouping.days, anchor), '7 груд. - 13 груд.');
    expect(bucketsTitle(ChartGrouping.years, anchor), 'Усі роки');
  });

  test('shiftChartAnchor', () {
    expect(shiftChartAnchor(ChartGrouping.months, anchor, -1), DateTime(2025, 12, 7));
    expect(shiftChartAnchor(ChartGrouping.weeks, anchor, 1), DateTime(2027, 1, 7));
    expect(shiftChartAnchor(ChartGrouping.days, anchor, 1), DateTime(2026, 12, 14));
    expect(shiftChartAnchor(ChartGrouping.years, anchor, 1), anchor);
  });

  test('overviewBars profit', () {
    final b = bucketsFor(ChartGrouping.months, anchor, firstDataDate: '2023-07-07');
    final bars = overviewBars(b, [
      txn('Income', 2500000, '2026-12-05'),
      txn('Expense', 160000, '2026-12-10'),
      txn('Expense', 999, '2026-12-11', removed: true),
      txn('Expense', 500, '2026-03-01'),
    ]);
    expect(bars[11].income, 2500000);
    expect(bars[11].expense, 160000);
    expect(bars[11].profit, 2340000);
    expect(bars[11].loss, 0);
    expect(bars[2].loss, 500);
    expect(bars[2].profit, 0);
  });

  test('stackedBars splits categories and ignores removed', () {
    final b = bucketsFor(ChartGrouping.months, anchor, firstDataDate: '2023-07-07');
    final s = stackedBars(b, [
      txn('Expense', 100, '2026-12-01', cat: 'x'),
      txn('Expense', 50, '2026-12-02', cat: 'x'),
      txn('Expense', 70, '2026-12-03', cat: 'y'),
      txn('Expense', 5, '2026-12-03'),
      txn('Expense', 900, '2026-12-03', cat: 'x', removed: true),
      txn('Income', 800, '2026-12-03', cat: 'z'),
    ], 'Expense');
    expect(s[11], {'x': 150, 'y': 70, '': 5});
    expect(s[0], isEmpty);
  });

  test('empty input yields zeros', () {
    final b = bucketsFor(ChartGrouping.weeks, anchor, firstDataDate: '2026-12-01');
    final bars = overviewBars(b, const []);
    expect(bars.length, b.length);
    expect(bars.every((x) => x.income == 0 && x.expense == 0 && x.profit == 0 && x.loss == 0), isTrue);
    expect(stackedBars(b, const [], 'Expense').every((m) => m.isEmpty), isTrue);
  });
}
