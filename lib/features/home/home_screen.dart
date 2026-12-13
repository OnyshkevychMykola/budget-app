import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/period.dart';
import '../../providers.dart';
import '../start/start_card.dart';
import 'donut_chart.dart';
import 'home_state.dart';

/// Main screen (UI-SPEC §3.1, §3A «Головна, заповнена»).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(balancesProvider);
    return summary.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Помилка: $e'))),
      data: (s) => s.allAccounts.isEmpty
          ? Scaffold(drawer: const AppDrawer(), appBar: AppBar(title: const Text('ObrBudget')), body: const StartCard())
          : _Home(summary: s),
    );
  }
}

class _Home extends ConsumerWidget {
  const _Home({required this.summary});
  final AccountsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(homeFilterProvider);
    final data = ref.watch(homeDataProvider);
    final account = f.accountUid == null
        ? null
        : summary.allAccounts.where((a) => a.uid == f.accountUid).firstOrNull;
    final balance = account == null
        ? formatMoney(summary.totalInBase, summary.baseCurrency)
        : formatMoney(summary.allBalances[account.uid] ?? 0, account.currencyCode);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        toolbarHeight: 110,
        title: InkWell(
          onTap: () => _pickAccount(context, ref, summary, f.accountUid),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text(account?.title ?? 'Загалом', style: const TextStyle(fontSize: 22)),
                const Icon(Icons.arrow_drop_down, color: Colors.white),
              ]),
              Text(balance, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Транзакції',
            icon: const Icon(AppIcons.receipt),
            onPressed: () => context.push('/transactions'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _TypeTabs(type: f.type, onChanged: ref.read(homeFilterProvider.notifier).setType),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Додати',
        onPressed: () => context.push('/tx/new?type=${f.type}${f.accountUid == null ? '' : '&account=${f.accountUid}'}'),
        child: const Icon(Icons.add, size: 32),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(children: [
                _PeriodTabs(filter: f),
                data.when(
                  loading: () => const SizedBox(height: 280, child: Center(child: CircularProgressIndicator())),
                  error: (e, _) => Padding(padding: const EdgeInsets.all(16), child: Text('Помилка: $e')),
                  data: (d) => _Chart(filter: f, data: d),
                ),
              ]),
            ),
          ),
          if (data.value case final d?)
            for (final r in d.rows)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(r.category?.color ?? 0xFF8A8A8A),
                    child: Icon(iconFor(r.category?.icon ?? 'question'), color: Colors.white),
                  ),
                  title: Text(r.category?.title ?? 'Без категорії', style: const TextStyle(fontSize: 18)),
                  trailing: SizedBox(
                    width: 170,
                    child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Text('${r.share.percent}%', style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Text(formatMoney(r.share.amount, d.baseCurrency),
                            style: const TextStyle(fontSize: 17), overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ),
                  onTap: r.category == null
                      ? null
                      : () => context.push(
                          '/category/${r.category!.uid}?type=${f.type}&from=${d.period.from}&to=${d.period.to}'),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _pickAccount(BuildContext context, WidgetRef ref, AccountsSummary s, String? current) async {
    final picked = await showDialog<(bool, String?)>(
      context: context,
      builder: (_) => _AccountDialog(summary: s, current: current),
    );
    if (picked != null && picked.$1) ref.read(homeFilterProvider.notifier).setAccount(picked.$2);
  }
}

class _TypeTabs extends StatelessWidget {
  const _TypeTabs({required this.type, required this.onChanged});
  final String type;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String value, String label) {
      final on = type == value;
      return Expanded(
        child: InkWell(
          onTap: () => onChanged(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: on ? Colors.white : Colors.transparent, width: 3)),
            ),
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: on ? Colors.white : const Color(0xFFCDDED4), fontSize: 22, fontWeight: FontWeight.w600)),
          ),
        ),
      );
    }

    return Row(children: [tab('Expense', 'ВИТРАТИ'), tab('Income', 'ДОХІД')]);
  }
}

class _PeriodTabs extends ConsumerWidget {
  const _PeriodTabs({required this.filter});
  final HomeFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(homeFilterProvider.notifier);
    Widget tab(String label, bool on, VoidCallback onTap) => Expanded(
          child: InkWell(
            onTap: onTap,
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
                        color: on ? AppColors.accentText : AppColors.textSecondary,
                        fontWeight: on ? FontWeight.w600 : FontWeight.normal)),
              ),
            ),
          ),
        );

    return Row(children: [
      tab('День', filter.kind == PeriodKind.day, () => n.setKind(PeriodKind.day)),
      tab('Тиждень', filter.kind == PeriodKind.week, () => n.setKind(PeriodKind.week)),
      tab('Місяць', filter.kind == PeriodKind.month, () => n.setKind(PeriodKind.month)),
      tab('Рік', filter.kind == PeriodKind.year, () => n.setKind(PeriodKind.year)),
      tab('Період', filter.kind == null, () async {
        final now = ref.read(todayProvider)();
        final r = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: DateTime(now.year + 1, 12, 31),
          initialDateRange: DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now),
        );
        if (r != null) n.setCustom(Period(isoDate(r.start), isoDate(r.end)));
      }),
    ]);
  }
}

class _Chart extends ConsumerWidget {
  const _Chart({required this.filter, required this.data});
  final HomeFilter filter;
  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(homeFilterProvider.notifier);
    final today = isoDate(ref.read(todayProvider)());
    final canMove = filter.kind != null;
    final showNext = canMove && !data.period.contains(today) && data.period.to.compareTo(today) < 0;
    return Column(children: [
      Row(children: [
        SizedBox(
          width: 48,
          child: canMove
              ? IconButton(
                  icon: const Icon(Icons.chevron_left, color: AppColors.textSecondary), onPressed: () => n.shift(-1))
              : null,
        ),
        Expanded(
          child: Text(data.label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: AppColors.text, decoration: TextDecoration.underline)),
        ),
        SizedBox(
          width: 48,
          child: showNext
              ? IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppColors.textSecondary), onPressed: () => n.shift(1))
              : null,
        ),
      ]),
      const SizedBox(height: 12),
      if (data.rows.isEmpty)
        Container(
          height: 200,
          margin: const EdgeInsets.symmetric(horizontal: 32),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFCDD5D2), width: 2),
          ),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Почніть додавати транзакції, щоб переглянути статистику',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: AppColors.text)),
          ),
        )
      else
        DonutChart(
          segments: [for (final r in data.rows) (r.share.amount, Color(r.category?.color ?? 0xFF8A8A8A))],
          centerText: formatMoney(data.total, data.baseCurrency),
        ),
      const SizedBox(height: 8),
    ]);
  }
}

class _AccountDialog extends StatefulWidget {
  const _AccountDialog({required this.summary, required this.current});
  final AccountsSummary summary;
  final String? current;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<_AccountDialog> {
  late String? _sel = widget.current;

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    Widget option(String? uid, String title, String amount) => ListTile(
          selected: _sel == uid,
          selectedColor: AppColors.accentText,
          title: Text(title),
          subtitle: Text(amount),
          onTap: () => setState(() => _sel = uid),
        );
    return AlertDialog(
      title: const Text('Виберіть рахунок'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(shrinkWrap: true, children: [
          option(null, 'Загалом', formatMoney(s.totalInBase, s.baseCurrency)),
          for (final (a, b) in s.accounts) option(a.uid, a.title, formatMoney(b, a.currencyCode)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('СКАСУВАТИ')),
        TextButton(onPressed: () => Navigator.pop(context, (true, _sel)), child: const Text('ВИБРАТИ')),
      ],
    );
  }
}
