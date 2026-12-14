import 'period.dart';

const _monthsNom = [
  'Січень', 'Лютий', 'Березень', 'Квітень', 'Травень', 'Червень',
  'Липень', 'Серпень', 'Вересень', 'Жовтень', 'Листопад', 'Грудень',
];
const _monthsGen = [
  'січня', 'лютого', 'березня', 'квітня', 'травня', 'червня',
  'липня', 'серпня', 'вересня', 'жовтня', 'листопада', 'грудня',
];
const _monthsShort = [
  'січ.', 'лют.', 'бер.', 'квіт.', 'трав.', 'черв.',
  'лип.', 'серп.', 'вер.', 'жовт.', 'лист.', 'груд.',
];
const _weekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'нд'];

/// Short month name with a trailing dot (`груд.`), [month] is 1..12.
String monthShortName(int month) => _monthsShort[month - 1];

/// Two-letter weekday (`пн`), [weekday] is DateTime.monday..sunday.
String weekdayShortName(int weekday) => _weekdays[weekday - 1];

DateTime _parse(String iso) {
  final p = iso.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

String _short(DateTime d, {bool withYear = false}) =>
    '${d.day} ${_monthsShort[d.month - 1]}${withYear ? ' ${d.year}' : ''}';

/// Label under the period tabs, as the old app writes it. [k] null means a
/// custom range. Years are shown only when the range spans two years.
String periodLabel(PeriodKind? k, Period p) {
  final from = _parse(p.from), to = _parse(p.to);
  switch (k) {
    case PeriodKind.day:
      return '${from.day} ${_monthsGen[from.month - 1]} ${from.year} р.';
    case PeriodKind.month:
      return '${_monthsNom[from.month - 1]} ${from.year}';
    case PeriodKind.year:
      return '${from.year}';
    case PeriodKind.week:
    case null:
      final years = from.year != to.year;
      return '${_short(from, withYear: years)} - ${_short(to, withYear: years)}';
  }
}

/// `7 грудня 2026 р. (пн)` — day group header.
String dayHeader(String isoDate) {
  final d = _parse(isoDate);
  return '${d.day} ${_monthsGen[d.month - 1]} ${d.year} р. (${_weekdays[d.weekday - 1]})';
}

/// Relative name for the date chips; empty for anything older.
String dateChipLabel(String isoDate, DateTime today) {
  // Calendar days in UTC: a 23-hour DST day still counts as one day.
  final d = _parse(isoDate);
  final days = DateTime.utc(today.year, today.month, today.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  return switch (days) { 0 => 'сьогодні', 1 => 'вчора', 2 => 'два дні тому', _ => '' };
}
