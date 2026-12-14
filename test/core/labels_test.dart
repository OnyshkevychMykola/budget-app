import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/labels.dart';
import 'package:obr_budget/core/period/period.dart';

void main() {
  test('period labels match the old app', () {
    expect(periodLabel(PeriodKind.week, const Period('2026-12-07', '2026-12-13')), '7 груд. - 13 груд.');
    expect(periodLabel(PeriodKind.week, const Period('2026-12-28', '2027-01-03')), '28 груд. 2026 - 3 січ. 2027');
    expect(periodLabel(PeriodKind.month, const Period('2026-12-01', '2026-12-31')), 'Грудень 2026');
    expect(periodLabel(PeriodKind.year, const Period('2026-01-01', '2026-12-31')), '2026');
    expect(periodLabel(PeriodKind.day, const Period('2026-12-07', '2026-12-07')), '7 грудня 2026 р.');
    expect(periodLabel(null, const Period('2026-11-03', '2026-12-07')), '3 лист. - 7 груд.');
  });
  test('day header has weekday', () {
    expect(dayHeader('2026-12-07'), '7 грудня 2026 р. (пн)');
    expect(dayHeader('2026-12-06'), '6 грудня 2026 р. (нд)');
  });
  test('date chips', () {
    final today = DateTime(2026, 12, 7);
    expect(dateChipLabel('2026-12-07', today), 'сьогодні');
    expect(dateChipLabel('2026-12-06', today), 'вчора');
    expect(dateChipLabel('2026-12-05', today), 'два дні тому');
    // DST starts in Kyiv on 2027-03-28: that day has 23 hours.
    expect(dateChipLabel('2027-03-28', DateTime(2027, 3, 29, 0, 30)), 'вчора');
    expect(dateChipLabel('2027-03-27', DateTime(2027, 3, 29)), 'два дні тому');
    expect(dateChipLabel('2026-12-01', today), '');
  });
}
