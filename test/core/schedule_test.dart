import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/schedule/schedule.dart';

List<String> occ(String start, Frequency f, String after, String until, {String? end}) =>
    occurrencesBetween(start, f, afterExclusive: after, untilInclusive: until, endDate: end);

void main() {
  test('monthly from the 31st clamps without drifting', () {
    expect(occ('2026-01-31', Frequency.month, '2026-01-31', '2026-04-30'), ['2026-02-28', '2026-03-31', '2026-04-30']);
  });

  test('quarterly from 30 Nov', () {
    expect(occ('2026-11-30', Frequency.quarter, '2026-11-30', '2027-03-01'), ['2027-02-28']);
  });

  test('yearly from a leap day', () {
    expect(occ('2024-02-29', Frequency.year, '2024-02-29', '2028-12-31'),
        ['2025-02-28', '2026-02-28', '2027-02-28', '2028-02-29']);
  });

  test('weekly and daily', () {
    expect(occ('2026-12-01', Frequency.week, '2026-11-30', '2026-12-16'), ['2026-12-01', '2026-12-08', '2026-12-15']);
    expect(occ('2026-12-30', Frequency.day, '2026-12-30', '2027-01-02'), ['2026-12-31', '2027-01-01', '2027-01-02']);
  });

  test('once happens a single time', () {
    expect(occ('2026-12-05', Frequency.once, '2026-12-01', '2027-12-31'), ['2026-12-05']);
    expect(occ('2026-12-05', Frequency.once, '2026-12-05', '2027-12-31'), isEmpty);
    expect(nextOccurrence('2026-12-05', Frequency.once, after: '2026-12-05'), isNull);
  });

  test('endDate stops the schedule', () {
    expect(occ('2026-01-15', Frequency.month, '2026-01-01', '2026-12-31', end: '2026-03-15'),
        ['2026-01-15', '2026-02-15', '2026-03-15']);
    expect(nextOccurrence('2026-01-15', Frequency.month, after: '2026-03-15', endDate: '2026-03-31'), isNull);
  });

  test('nextOccurrence', () {
    expect(nextOccurrence('2026-01-31', Frequency.month, after: '2026-02-28'), '2026-03-31');
    expect(nextOccurrence('2026-12-20', Frequency.week, after: '2026-12-01'), '2026-12-20');
  });

  test('stored names round-trip', () {
    for (final f in Frequency.values) {
      expect(Frequency.fromStored(f.stored), f);
    }
    expect(Frequency.quarter.stored, 'Quarter');
  });
}
