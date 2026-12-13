import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/period.dart';

void main() {
  test('month shift clamps to the shorter month', () {
    expect(shiftAnchor(PeriodKind.month, DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
    expect(shiftAnchor(PeriodKind.month, DateTime(2028, 3, 31), -1), DateTime(2028, 2, 29));
  });
  test('week shift crosses New Year', () {
    expect(shiftAnchor(PeriodKind.week, DateTime(2026, 12, 30), 1), DateTime(2027, 1, 6));
    expect(periodFor(PeriodKind.week, shiftAnchor(PeriodKind.week, DateTime(2026, 12, 30), 1)),
        const Period('2027-01-04', '2027-01-10'));
  });
  test('year shift clamps 29 February', () {
    expect(shiftAnchor(PeriodKind.year, DateTime(2024, 2, 29), -1), DateTime(2023, 2, 28));
  });
  test('day shift crosses month', () {
    expect(shiftAnchor(PeriodKind.day, DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
  });
}
