import '../balance/balance.dart';
import '../period/labels.dart';
import '../period/period.dart';

enum ChartGrouping { years, months, weeks, days }

class Bucket {
  const Bucket(this.period, this.label, [this.sublabel]);

  final Period period;
  final String label;
  final String? sublabel;
}

const _monthLabels = ['січ', 'лют', 'бер', 'кві', 'тра', 'чер', 'лип', 'сер', 'вер', 'жов', 'лис', 'гру'];

DateTime _parse(String iso) {
  final p = iso.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

List<Bucket> bucketsFor(
  ChartGrouping g,
  DateTime anchor, {
  required String firstDataDate,
  int firstWeekday = DateTime.monday,
}) {
  switch (g) {
    case ChartGrouping.years:
      final first = int.parse(firstDataDate.substring(0, 4));
      final last = anchor.year < first ? first : anchor.year;
      return [
        for (var y = first; y <= last; y++)
          Bucket(periodFor(PeriodKind.year, DateTime.utc(y, 1, 1)), '$y'),
      ];
    case ChartGrouping.months:
      return [
        for (var m = 1; m <= 12; m++)
          Bucket(periodFor(PeriodKind.month, DateTime.utc(anchor.year, m, 1)), _monthLabels[m - 1]),
      ];
    case ChartGrouping.weeks:
      final month = periodFor(PeriodKind.month, anchor);
      final sub = monthShortName(anchor.month);
      final out = <Bucket>[];
      var d = _parse(month.from);
      while (isoDate(d).compareTo(month.to) <= 0) {
        final w = periodFor(PeriodKind.week, d, firstWeekday: firstWeekday);
        out.add(Bucket(w, '${_parse(w.from).day}–${_parse(w.to).day}', sub));
        d = DateTime.utc(_parse(w.to).year, _parse(w.to).month, _parse(w.to).day + 1);
      }
      return out;
    case ChartGrouping.days:
      final w = periodFor(PeriodKind.week, anchor, firstWeekday: firstWeekday);
      final start = _parse(w.from);
      return [
        for (var i = 0; i < 7; i++)
          () {
            final d = DateTime.utc(start.year, start.month, start.day + i);
            final iso = isoDate(d);
            return Bucket(Period(iso, iso), '${d.day}', weekdayShortName(d.weekday));
          }(),
      ];
  }
}

String bucketsTitle(ChartGrouping g, DateTime anchor, {int firstWeekday = DateTime.monday}) {
  switch (g) {
    case ChartGrouping.years:
      return 'Усі роки';
    case ChartGrouping.months:
      return periodLabel(PeriodKind.year, periodFor(PeriodKind.year, anchor));
    case ChartGrouping.weeks:
      return periodLabel(PeriodKind.month, periodFor(PeriodKind.month, anchor));
    case ChartGrouping.days:
      return periodLabel(PeriodKind.week, periodFor(PeriodKind.week, anchor, firstWeekday: firstWeekday));
  }
}

DateTime shiftChartAnchor(ChartGrouping g, DateTime anchor, int delta) {
  switch (g) {
    case ChartGrouping.years:
      return anchor;
    case ChartGrouping.months:
      return shiftAnchor(PeriodKind.year, anchor, delta);
    case ChartGrouping.weeks:
      return shiftAnchor(PeriodKind.month, anchor, delta);
    case ChartGrouping.days:
      return shiftAnchor(PeriodKind.week, anchor, delta);
  }
}

class OverviewBar {
  const OverviewBar(this.income, this.expense)
      : profit = income > expense ? income - expense : 0,
        loss = expense > income ? expense - income : 0;

  final int income;
  final int expense;
  final int profit;
  final int loss;
}

List<OverviewBar> overviewBars(List<Bucket> b, List<TxnRec> txns) {
  final income = List.filled(b.length, 0);
  final expense = List.filled(b.length, 0);
  for (final t in txns) {
    if (t.isRemoved) continue;
    for (var i = 0; i < b.length; i++) {
      if (!b[i].period.contains(t.date)) continue;
      if (t.type == 'Income') {
        income[i] += t.amountInDefaultCurrency;
      } else if (t.type == 'Expense') {
        expense[i] += t.amountInDefaultCurrency;
      }
      break;
    }
  }
  return [for (var i = 0; i < b.length; i++) OverviewBar(income[i], expense[i])];
}

List<Map<String, int>> stackedBars(List<Bucket> b, List<TxnRec> txns, String type) {
  final out = [for (final _ in b) <String, int>{}];
  for (final t in txns) {
    if (t.isRemoved || t.type != type) continue;
    for (var i = 0; i < b.length; i++) {
      if (!b[i].period.contains(t.date)) continue;
      final k = t.categoryUid ?? '';
      out[i][k] = (out[i][k] ?? 0) + t.amountInDefaultCurrency;
      break;
    }
  }
  return out;
}
