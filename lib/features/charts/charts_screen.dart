import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/theme.dart';
import '../../core/balance/balance.dart';
import '../../core/charts/buckets.dart';
import '../../core/money/money_format.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';
import '../home/filter_widgets.dart';
import 'bar_chart.dart';

const _income = AppColors.primary;
const _expense = AppColors.secondary;
const _profit = Color(0xFF74B8F5);
const _loss = Color(0xFFFF8A5C);
const _noCategory = Color(0xFF8A8A8A);

/// Every non-removed transaction, live (the screen filters by account).
final _chartTxnsProvider = StreamProvider<List<TxnRec>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.txns)..where((t) => t.isRemoved.not())).watch().map((rows) => [
        for (final t in rows)
          TxnRec(
            accountUid: t.accountUid,
            type: t.type,
            amountInAccountCurrency: t.amountInAccountCurrency,
            amountInDefaultCurrency: t.amountInDefaultCurrency,
            categoryUid: t.categoryUid,
            date: t.date,
          ),
      ]);
});

String _money(int v) => formatMoney(v, 'UAH');

/// «Діаграми» (UI-SPEC §3.7, §3A).
class ChartsScreen extends ConsumerStatefulWidget {
  const ChartsScreen({super.key});

  @override
  ConsumerState<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends ConsumerState<ChartsScreen> {
  /// `All`, `Expense` or `Income`.
  String _type = 'All';
  ChartGrouping _grouping = ChartGrouping.months;
  DateTime? _anchor;
  String? _accountUid;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider)();
    final anchor = _anchor ?? today;
    final summary = ref.watch(balancesProvider).value;
    final all = ref.watch(_chartTxnsProvider).value;
    final cats = ref.watch(categoriesByUidProvider).value ?? const <String, Category>{};
    final firstWeekday = ref.watch(prefsProvider.select((p) => p?.firstWeekday ?? DateTime.monday));

    final txns = all == null
        ? const <TxnRec>[]
        : [for (final t in all) if (_accountUid == null || t.accountUid == _accountUid) t];
    final first = txns.isEmpty ? null : txns.map((t) => t.date).reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    final buckets = bucketsFor(_grouping, anchor, firstDataDate: first ?? _iso(today), firstWeekday: firstWeekday);
    final groups = _groups(buckets, txns, cats);
    final hasData = groups.any((g) => g.semanticsLabel.isNotEmpty);

    final canMove = _grouping != ChartGrouping.years;
    final showNext = canMove && bucketsTitle(_grouping, anchor, firstWeekday: firstWeekday) !=
        bucketsTitle(_grouping, today, firstWeekday: firstWeekday);
    final account = summary?.allAccounts.where((a) => a.uid == _accountUid).firstOrNull;
    final sel = _selected;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Діаграми'),
        actions: [
          TextButton(
            onPressed: summary == null ? null : () => _pickAccount(summary),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(account?.title ?? 'Загалом', style: const TextStyle(color: Colors.white, fontSize: 16)),
              const Icon(Icons.arrow_drop_down, color: Colors.white),
            ]),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _ChartTypeTabs(type: _type, onChanged: (v) => setState(() {
            _type = v;
            _selected = null;
          })),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(children: [
                _groupingTabs(),
                Row(children: [
                  SizedBox(
                    width: 48,
                    child: canMove
                        ? IconButton(
                            icon: Icon(Icons.chevron_left, color: AppPalette.of(context).textSecondary),
                            onPressed: () => _shift(anchor, -1))
                        : null,
                  ),
                  Expanded(
                    child: Text(bucketsTitle(_grouping, anchor, firstWeekday: firstWeekday),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, color: AppPalette.of(context).text, decoration: TextDecoration.underline)),
                  ),
                  SizedBox(
                    width: 48,
                    child: showNext
                        ? IconButton(
                            icon: Icon(Icons.chevron_right, color: AppPalette.of(context).textSecondary),
                            onPressed: () => _shift(anchor, 1))
                        : null,
                  ),
                ]),
                const SizedBox(height: 12),
                if (all == null)
                  const SizedBox(height: 220, child: Center(child: CircularProgressIndicator()))
                else if (!hasData)
                  SizedBox(
                    height: 220,
                    child: Center(
                      child: Text('Немає даних за цей період',
                          style: TextStyle(fontSize: 17, color: AppPalette.of(context).textSecondary)),
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: BarChart(
                      groups: groups,
                      selected: sel != null && sel < groups.length ? sel : null,
                      onSelect: (i) => setState(() => _selected = i),
                    ),
                  ),
                  if (_type == 'All') const _Legend(),
                  if (sel != null && sel < groups.length) _Tooltip(group: groups[sel]),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupingTabs() {
    Widget tab(String label, ChartGrouping g) {
      final on = _grouping == g;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() {
            _grouping = g;
            _anchor = null;
            _selected = null;
          }),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: on ? AppColors.primary : Colors.transparent, width: 3)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 17,
                      color: on ? AppPalette.of(context).accentText : AppPalette.of(context).textSecondary,
                      fontWeight: on ? FontWeight.w600 : FontWeight.normal)),
            ),
          ),
        ),
      );
    }

    return Row(children: [
      tab('за роками', ChartGrouping.years),
      tab('по місяцях', ChartGrouping.months),
      tab('по тижнях', ChartGrouping.weeks),
      tab('за датою', ChartGrouping.days),
    ]);
  }

  void _shift(DateTime anchor, int delta) =>
      setState(() {
        _anchor = shiftChartAnchor(_grouping, anchor, delta);
        _selected = null;
      });

  Future<void> _pickAccount(AccountsSummary s) async {
    final picked = await showDialog<(bool, String?)>(
      context: context,
      builder: (_) => AccountPickerDialog(summary: s, current: _accountUid),
    );
    if (picked != null && picked.$1) {
      setState(() {
        _accountUid = picked.$2;
        _selected = null;
      });
    }
  }

  List<BarGroup> _groups(List<Bucket> buckets, List<TxnRec> txns, Map<String, Category> cats) {
    if (_type == 'All') {
      final bars = overviewBars(buckets, txns);
      return [
        for (var i = 0; i < buckets.length; i++)
          () {
            final b = bars[i];
            final parts = [
              if (b.income > 0) ('дохід', b.income, _income),
              if (b.expense > 0) ('витрати', b.expense, _expense),
              if (b.profit > 0) ('прибуток', b.profit, _profit),
              if (b.loss > 0) ('втрати', b.loss, _loss),
            ];
            return BarGroup(
              label: buckets[i].label,
              sublabel: buckets[i].sublabel,
              bars: [
                for (final p in parts) [BarSegment(p.$2, p.$3)],
              ],
              semanticsLabel: parts.isEmpty
                  ? ''
                  : '${buckets[i].label}: ${[for (final p in parts) '${p.$1} ${_money(p.$2)}'].join(', ')}',
            );
          }(),
      ];
    }
    final stacks = stackedBars(buckets, txns, _type);
    return [
      for (var i = 0; i < buckets.length; i++)
        () {
          final entries = stacks[i].entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final total = entries.fold(0, (a, e) => a + e.value);
          return BarGroup(
            label: buckets[i].label,
            sublabel: buckets[i].sublabel,
            bars: entries.isEmpty
                ? const []
                : [
                    [
                      for (final e in entries)
                        BarSegment(e.value, cats[e.key] == null ? _noCategory : Color(cats[e.key]!.color)),
                    ],
                  ],
            semanticsLabel: entries.isEmpty
                ? ''
                : '${buckets[i].label}: ${_money(total)}${entries.length > 1 ? ' (${[
                    for (final e in entries) '${cats[e.key]?.title ?? 'Без категорії'} ${_money(e.value)}'
                  ].join(', ')})' : ''}',
          );
        }(),
    ];
  }
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// ЗАГАЛЬНІ / ВИТРАТИ / ДОХІД, same look as the two-tab [TypeTabs].
class _ChartTypeTabs extends StatelessWidget {
  const _ChartTypeTabs({required this.type, required this.onChanged});
  final String type;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String value, String label) {
      final on = type == value;
      return Expanded(
        child: InkWell(
          onTap: () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: on ? Colors.white : Colors.transparent, width: 3)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      style: TextStyle(
                          color: on ? Colors.white : const Color(0xFFCDDED4), fontSize: 20, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(children: [tab('All', 'ЗАГАЛЬНІ'), tab('Expense', 'ВИТРАТИ'), tab('Income', 'ДОХІД')]);
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 12, color: c),
          const SizedBox(width: 4),
          Text(t, style: TextStyle(fontSize: 13, color: AppPalette.of(context).text)),
        ]);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [item(_income, 'дохід'), item(_expense, 'витрати'), item(_profit, 'прибуток'), item(_loss, 'втрати')],
      ),
    );
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({required this.group});
  final BarGroup group;

  @override
  Widget build(BuildContext context) {
    final title = group.sublabel == null ? group.label : '${group.label} ${group.sublabel}';
    final body = group.semanticsLabel.isEmpty ? '' : group.semanticsLabel.substring(group.label.length + 2);
    return Card(
      key: const Key('chart-tooltip'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: AppPalette.of(context).background,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(body.isEmpty ? 'Немає даних' : body, style: const TextStyle(fontSize: 15)),
        ]),
      ),
    );
  }
}
