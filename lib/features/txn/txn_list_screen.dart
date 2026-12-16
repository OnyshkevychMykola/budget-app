import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';
import '../home/filter_widgets.dart';
import '../home/home_state.dart';
import 'txn_rows.dart';

/// Starts from whatever the home screen shows, then lives on its own.
class TxnListFilterNotifier extends HomeFilterNotifier {
  @override
  HomeFilter build() => ref.read(homeFilterProvider);
}

final txnListFilterProvider = NotifierProvider<HomeFilterNotifier, HomeFilter>(TxnListFilterNotifier.new);

/// Transaction list (UI-SPEC §3.2, §3A).
class TxnListScreen extends ConsumerStatefulWidget {
  const TxnListScreen({super.key});

  @override
  ConsumerState<TxnListScreen> createState() => _TxnListScreenState();
}

class _TxnListScreenState extends ConsumerState<TxnListScreen> {
  bool _byAmount = false;
  bool _searching = false;
  String _query = '';
  Set<String> _onlyCategories = {};

  @override
  Widget build(BuildContext context) {
    final f = ref.watch(txnListFilterProvider);
    final summary = ref.watch(balancesProvider).value;
    final categories = ref.watch(categoriesByUidProvider).value ?? const {};
    final accounts = {for (final a in summary?.allAccounts ?? const <Account>[]) a.uid: a};
    final account = f.accountUid == null ? null : accounts[f.accountUid];
    final txnsStream = ref.watch(txnRepoProvider).watchBetween(f.period, type: f.type, accountUid: f.accountUid);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: _searching
            ? TextField(
                key: const Key('search'),
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                    hintText: 'Пошук', hintStyle: TextStyle(color: Colors.white70), border: InputBorder.none),
                onChanged: (v) => setState(() => _query = v),
              )
            : InkWell(
                onTap: summary == null ? null : () => _pickAccount(summary, f.accountUid),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Транзакції', style: TextStyle(fontSize: 20)),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(account?.title ?? 'Загалом', style: const TextStyle(fontSize: 18)),
                    const Icon(Icons.arrow_drop_down, color: Colors.white),
                  ]),
                ]),
              ),
        actions: [
          IconButton(
            tooltip: 'Пошук',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) _query = '';
            }),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: TypeTabs(
            type: f.type,
            onChanged: (v) {
              // Categories belong to one type: a filter from the other one would hide everything.
              if (v != f.type) setState(() => _onlyCategories = {});
              ref.read(txnListFilterProvider.notifier).setType(v);
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Додати',
        onPressed: () => context.push('/tx/new?type=${f.type}'),
        child: const Icon(Icons.add, size: 32),
      ),
      body: StreamBuilder<List<Txn>>(
        stream: txnsStream,
        builder: (context, snap) {
          final all = snap.data ?? const <Txn>[];
          final q = _query.trim().toLowerCase();
          final shown = all.where((t) {
            if (_onlyCategories.isNotEmpty && !_onlyCategories.contains(t.categoryUid)) return false;
            if (q.isEmpty) return true;
            final title = categories[t.categoryUid]?.title.toLowerCase() ?? '';
            return t.comment.toLowerCase().contains(q) || title.contains(q);
          }).toList();
          final total = shown.fold<int>(0, (a, t) => a + t.amountInDefaultCurrency);
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(children: [
                    PeriodTabs(filter: f, provider: txnListFilterProvider),
                    PeriodNavigator(filter: f, provider: txnListFilterProvider),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 12, 0),
                child: Row(children: [
                  Expanded(
                    child: Text('Загалом: ${formatMoney(total, summary?.baseCurrency ?? 'UAH')}',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppPalette.of(context).text)),
                  ),
                  IconButton(
                    tooltip: 'Фільтр',
                    icon: Icon(Icons.filter_alt_outlined,
                        color: _onlyCategories.isEmpty ? AppPalette.of(context).textSecondary : AppPalette.of(context).accentText),
                    onPressed: () => _filter(categories.values.where((c) => c.type == f.type).toList()),
                  ),
                  PopupMenuButton<bool>(
                    tooltip: 'Сортування',
                    icon: Icon(Icons.sort, color: AppPalette.of(context).textSecondary),
                    onSelected: (v) => setState(() => _byAmount = v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: false, child: Text('За датою')),
                      PopupMenuItem(value: true, child: Text('За сумою')),
                    ],
                  ),
                ]),
              ),
              if (shown.isEmpty)
                Padding(
                  padding: EdgeInsets.all(48),
                  child: Text('За вибраний період не було транзакцій',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: AppPalette.of(context).textSecondary)),
                )
              else
                TxnRows(txns: shown, categories: categories, accounts: accounts, byAmount: _byAmount),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickAccount(AccountsSummary s, String? current) async {
    final picked = await showDialog<(bool, String?)>(
      context: context,
      builder: (_) => AccountPickerDialog(summary: s, current: current),
    );
    if (picked != null && picked.$1) ref.read(txnListFilterProvider.notifier).setAccount(picked.$2);
  }

  Future<void> _filter(List<Category> options) async {
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(options: options, selected: _onlyCategories),
    );
    if (result != null) setState(() => _onlyCategories = result);
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.options, required this.selected});
  final List<Category> options;
  final Set<String> selected;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final Set<String> _sel = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Фільтри', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
        ),
        Flexible(
          child: ListView(shrinkWrap: true, children: [
            for (final c in widget.options)
              CheckboxListTile(
                title: Text(c.title),
                value: _sel.contains(c.uid),
                onChanged: (v) => setState(() => v! ? _sel.add(c.uid) : _sel.remove(c.uid)),
              ),
          ]),
        ),
        OverflowBar(alignment: MainAxisAlignment.end, children: [
          TextButton(onPressed: () => Navigator.pop(context, <String>{}), child: const Text('СКИНУТИ ВСЕ')),
          TextButton(onPressed: () => Navigator.pop(context, _sel), child: const Text('ЗАСТОСУВАТИ')),
        ]),
      ]),
    );
  }
}
