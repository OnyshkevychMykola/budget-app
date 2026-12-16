import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/labels.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';
import '../home/filter_widgets.dart';
import '../home/home_state.dart';
import 'delete_transfer.dart';

final transfersFilterProvider = NotifierProvider<HomeFilterNotifier, HomeFilter>(HomeFilterNotifier.new);

/// Transfer history with opening balances (UI-SPEC §3A «Історія переказів»).
class TransferHistoryScreen extends ConsumerWidget {
  const TransferHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(transfersFilterProvider);
    final accounts = {for (final a in ref.watch(balancesProvider).value?.allAccounts ?? const <Account>[]) a.uid: a};
    return Scaffold(
      appBar: AppBar(title: const Text('Перекази')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Новий переказ',
        onPressed: () => context.push('/transfers/new'),
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: StreamBuilder<List<Transfer>>(
        stream: ref.watch(transferRepoProvider).watchBetween(f.period),
        builder: (context, snap) {
          final list = snap.data ?? const <Transfer>[];
          final days = <String, List<Transfer>>{};
          for (final t in list) {
            days.putIfAbsent(t.date, () => []).add(t);
          }
          final keys = days.keys.toList()..sort((a, b) => b.compareTo(a));
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(children: [
                    PeriodTabs(filter: f, provider: transfersFilterProvider),
                    PeriodNavigator(filter: f, provider: transfersFilterProvider),
                  ]),
                ),
              ),
              if (list.isEmpty)
                Padding(
                  padding: EdgeInsets.all(48),
                  child: Text('За вибраний період не було переказів',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: AppPalette.of(context).textSecondary)),
                ),
              for (final d in keys) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 12, 16, 4),
                  child: Text(dayHeader(d), style: TextStyle(fontSize: 17, color: AppPalette.of(context).textSecondary)),
                ),
                for (final t in days[d]!) _row(context, ref, t, accounts),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, Transfer t, Map<String, Account> accounts) {
    final big = TextStyle(fontSize: 18, color: AppPalette.of(context).text);
    if (t.fromAccountUid == null) {
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.transparent,
          child: Icon(Icons.monetization_on_outlined, color: AppPalette.of(context).text, size: 32),
        ),
        title: Text(accounts[t.toAccountUid]?.title ?? '', style: big),
        subtitle: const Text('Початковий баланс'),
        trailing: Text(formatMoney(t.toAmount, t.toCurrencyCode, showSign: true), style: big),
      );
    }
    final same = t.fromCurrencyCode == t.toCurrencyCode;
    final amount = same
        ? formatMoney(t.fromAmount, t.fromCurrencyCode)
        : '${formatMoney(t.toAmount, t.toCurrencyCode)} ← ${formatMoney(t.fromAmount, t.fromCurrencyCode)}';
    return ListTile(
      leading: Icon(Icons.arrow_downward, color: AppPalette.of(context).text),
      title: Text(accounts[t.fromAccountUid]?.title ?? '', style: big),
      subtitle: Text(accounts[t.toAccountUid]?.title ?? '', style: big),
      trailing: Text(amount, style: big),
      onTap: () => context.push('/transfers/${t.uid}/edit'),
      onLongPress: () => confirmDeleteTransfer(context, ref, t.uid),
    );
  }
}
