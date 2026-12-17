import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/ai/ai_entry.dart';
import 'ai_entry_dialog.dart';
import '../../app/app_drawer.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/period.dart';
import '../../providers.dart';
import '../start/start_card.dart';
import 'donut_chart.dart';
import 'filter_widgets.dart';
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
    // Monthly limit (in the base currency) is only meaningful in the month view.
    int? limit(HomeRow r) => f.kind == PeriodKind.month ? r.category?.limitAmount : null;
    bool over(HomeRow r) => limit(r) != null && r.share.amount > limit(r)!;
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
          if (ref.watch(aiReadyProvider))
            IconButton(
              tooltip: 'Швидке введення',
              icon: const Icon(AppIcons.sparkle),
              onPressed: () async {
                final p = await showDialog<TxnPrefill>(context: context, builder: (_) => const AiEntryDialog());
                if (p != null && context.mounted) context.push('/tx/new', extra: p);
              },
            ),
          IconButton(
            tooltip: 'Транзакції',
            icon: const Icon(AppIcons.receipt),
            onPressed: () => context.push('/transactions'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: TypeTabs(type: f.type, onChanged: ref.read(homeFilterProvider.notifier).setType),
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
                PeriodTabs(filter: f, provider: homeFilterProvider),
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
                  // Title takes the free space and never wraps; % and amount
                  // keep their natural width (UI-SPEC §3A row layout).
                  title: LayoutBuilder(
                    builder: (context, c) => Row(children: [
                      Expanded(
                        child: Text(r.category?.title ?? 'Без категорії',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18)),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: c.maxWidth * 0.6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text('${r.share.percent}%',
                                style: TextStyle(fontSize: 16, color: AppPalette.of(context).textSecondary)),
                            const SizedBox(width: 12),
                            Text(formatMoney(r.share.amount, d.baseCurrency),
                                style: TextStyle(fontSize: 17, color: over(r) ? AppColors.error : null)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                  subtitle: limit(r) == null
                      ? null
                      : Align(
                          alignment: Alignment.centerRight,
                          child: Text('з ${formatMoney(limit(r)!, d.baseCurrency)}',
                              style: TextStyle(fontSize: 14, color: AppPalette.of(context).textSecondary)),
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
      builder: (_) => AccountPickerDialog(summary: s, current: current),
    );
    if (picked != null && picked.$1) ref.read(homeFilterProvider.notifier).setAccount(picked.$2);
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.filter, required this.data});
  final HomeFilter filter;
  final HomeData data;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      PeriodNavigator(filter: filter, provider: homeFilterProvider),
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
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Почніть додавати транзакції, щоб переглянути статистику',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: AppPalette.of(context).text)),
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
