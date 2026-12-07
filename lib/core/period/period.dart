enum PeriodKind { day, week, month, year }

/// Inclusive range of local calendar dates, as `YYYY-MM-DD` strings.
/// String comparison of ISO dates equals chronological comparison.
class Period {
  const Period(this.from, this.to);

  final String from;
  final String to;

  bool contains(String date) => date.compareTo(from) >= 0 && date.compareTo(to) <= 0;

  @override
  bool operator ==(Object other) => other is Period && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'Period($from..$to)';
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The period of kind [k] containing [anchor]'s calendar date.
/// Works on calendar fields only, so DST and time of day never shift it.
Period periodFor(PeriodKind k, DateTime anchor, {int firstWeekday = DateTime.monday}) {
  final day = DateTime.utc(anchor.year, anchor.month, anchor.day);
  switch (k) {
    case PeriodKind.day:
      return Period(isoDate(day), isoDate(day));
    case PeriodKind.week:
      final back = (day.weekday - firstWeekday) % 7;
      final start = day.subtract(Duration(days: back));
      return Period(isoDate(start), isoDate(start.add(const Duration(days: 6))));
    case PeriodKind.month:
      final last = DateTime.utc(day.year, day.month + 1, 0);
      return Period(isoDate(DateTime.utc(day.year, day.month, 1)), isoDate(last));
    case PeriodKind.year:
      return Period('${day.year.toString().padLeft(4, '0')}-01-01', '${day.year.toString().padLeft(4, '0')}-12-31');
  }
}
