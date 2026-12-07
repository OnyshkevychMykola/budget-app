import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/period.dart';

void main() {
  test('week starts on Monday', () {
    expect(periodFor(PeriodKind.week, DateTime(2026, 12, 7)), const Period('2026-12-07', '2026-12-13'));
  });
  test('Sunday belongs to the week that started the previous Monday', () {
    expect(periodFor(PeriodKind.week, DateTime(2026, 12, 6)), const Period('2026-11-30', '2026-12-06'));
  });
  test('week can start on Sunday when configured', () {
    expect(periodFor(PeriodKind.week, DateTime(2026, 12, 7), firstWeekday: DateTime.sunday),
        const Period('2026-12-06', '2026-12-12'));
  });
  test('month covers its last day, February non-leap', () {
    expect(periodFor(PeriodKind.month, DateTime(2026, 2, 10)), const Period('2026-02-01', '2026-02-28'));
  });
  test('leap February', () {
    expect(periodFor(PeriodKind.month, DateTime(2028, 2, 1)), const Period('2028-02-01', '2028-02-29'));
  });
  test('year and day', () {
    expect(periodFor(PeriodKind.year, DateTime(2026, 7, 1)), const Period('2026-01-01', '2026-12-31'));
    expect(periodFor(PeriodKind.day, DateTime(2026, 7, 1, 23, 59)), const Period('2026-07-01', '2026-07-01'));
  });
  test('Period.contains is inclusive', () {
    const p = Period('2026-12-07', '2026-12-13');
    expect(p.contains('2026-12-07'), isTrue);
    expect(p.contains('2026-12-13'), isTrue);
    expect(p.contains('2026-12-06'), isFalse);
  });
}
