import '../period/period.dart';

/// How often a reminder / regular payment repeats.
enum Frequency {
  once,
  day,
  week,
  month,
  quarter,
  year;

  /// Stored name: `Once`, `Day`, `Week`, `Month`, `Quarter`, `Year`.
  String get stored => name[0].toUpperCase() + name.substring(1);

  static Frequency fromStored(String s) =>
      Frequency.values.firstWhere((f) => f.stored == s, orElse: () => throw ArgumentError('Unknown frequency $s'));
}

DateTime _parse(String iso) {
  final p = iso.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// The [k]-th occurrence counted from [start] (not from the previous one), so
/// month-end clamping never drifts: 31 Jan → 28 Feb → 31 Mar → 30 Apr.
DateTime _kth(DateTime start, Frequency f, int k) {
  switch (f) {
    case Frequency.once:
      return start;
    case Frequency.day:
      return DateTime.utc(start.year, start.month, start.day + k);
    case Frequency.week:
      return DateTime.utc(start.year, start.month, start.day + 7 * k);
    case Frequency.month:
      return _addMonths(start, k);
    case Frequency.quarter:
      return _addMonths(start, 3 * k);
    case Frequency.year:
      return _addMonths(start, 12 * k);
  }
}

DateTime _addMonths(DateTime start, int months) {
  final first = DateTime.utc(start.year, start.month + months, 1);
  final last = DateTime.utc(first.year, first.month + 1, 0).day;
  return DateTime.utc(first.year, first.month, start.day < last ? start.day : last);
}

/// Occurrence dates (`YYYY-MM-DD`) in `(afterExclusive, untilInclusive]`,
/// never past [endDate].
List<String> occurrencesBetween(
  String startDate,
  Frequency f, {
  required String afterExclusive,
  required String untilInclusive,
  String? endDate,
}) {
  final start = _parse(startDate);
  final limit = endDate != null && endDate.compareTo(untilInclusive) < 0 ? endDate : untilInclusive;
  final out = <String>[];
  for (var k = 0;; k++) {
    final d = isoDate(_kth(start, f, k));
    if (d.compareTo(limit) > 0) break;
    if (d.compareTo(afterExclusive) > 0) out.add(d);
    if (f == Frequency.once) break;
  }
  return out;
}

/// The first occurrence strictly after [after], or null when the schedule
/// has ended.
String? nextOccurrence(String startDate, Frequency f, {required String after, String? endDate}) {
  final start = _parse(startDate);
  for (var k = 0;; k++) {
    final d = isoDate(_kth(start, f, k));
    if (endDate != null && d.compareTo(endDate) > 0) return null;
    if (d.compareTo(after) > 0) return d;
    if (f == Frequency.once) return null;
  }
}
