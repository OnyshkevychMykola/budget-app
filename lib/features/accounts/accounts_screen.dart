import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/currency.dart';
import '../../core/money/money_format.dart';
import '../start/start_card.dart';
import '../../providers.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(balancesProvider);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Рахунки'),
        actions: [
          IconButton(
            tooltip: 'Імпорт',
            icon: const Icon(AppIcons.downloadSimple),
            onPressed: () => context.push('/import'),
          ),
        ],
      ),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Помилка: $e')),
        data: (s) => s.allAccounts.isEmpty ? const StartCard() : _List(s),
      ),
      floatingActionButton: summary.value?.allAccounts.isEmpty ?? true
          ? null
          : FloatingActionButton(
              tooltip: 'Додати рахунок',
              onPressed: () => context.push('/accounts/new'),
              child: const Icon(Icons.add, size: 32),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.s);
  final AccountsSummary s;

  @override
  Widget build(BuildContext context) {
    final archived = s.allAccounts.where((a) => a.isArchived).toList();
    Widget action(IconData icon, String label, String route) => Expanded(
          child: InkWell(
            onTap: () => context.push(route),
            child: Column(children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                child: Icon(icon, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppPalette.of(context).text)),
            ]),
          ),
        );
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        const SizedBox(height: 24),
        Center(child: Text('Загалом:', style: TextStyle(fontSize: 22, color: AppPalette.of(context).textSecondary))),
        Center(
          child: Text(
            formatMoney(s.totalInBase, s.baseCurrency),
            style: TextStyle(fontSize: 40, fontWeight: FontWeight.w600, color: AppPalette.of(context).text),
          ),
        ),
        if (s.missingRates.isNotEmpty)
          Center(
            child: Text(
              missingRatesLabel(s.missingRates),
              style: const TextStyle(fontSize: 15, color: AppColors.error),
            ),
          ),
        const SizedBox(height: 20),
        Row(children: [
          action(Icons.history, 'Історія переказів', '/transfers'),
          action(Icons.swap_horiz, 'Новий переказ', '/transfers/new'),
        ]),
        const SizedBox(height: 16),
        for (final (a, balance) in s.accounts)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: Color(a.color),
                child: Icon(iconFor(a.icon), color: Colors.white),
              ),
              title: Text(a.title, style: const TextStyle(fontSize: 18)),
              trailing: Text(formatMoney(balance, a.currencyCode), style: const TextStyle(fontSize: 18)),
              onTap: () => context.push('/accounts/${a.uid}/edit'),
            ),
          ),
        if (archived.isNotEmpty)
          ExpansionTile(
            title: Text('Архів (${archived.length})', style: TextStyle(color: AppPalette.of(context).textSecondary)),
            children: [
              for (final a in archived)
                ListTile(
                  leading: Icon(iconFor(a.icon), color: Color(a.color)),
                  title: Text(a.title),
                  trailing: Text(formatMoney(s.allBalances[a.uid] ?? 0, a.currencyCode)),
                  onTap: () => context.push('/accounts/${a.uid}/edit'),
                ),
            ],
          ),
      ],
    );
  }
}

/// `без курсу: ETH, SOL` — currencies left out of the total.
String missingRatesLabel(Set<String> codes) =>
    'без курсу: ${(codes.map((c) => CurrencyRegistry.of(c).symbol).toList()..sort()).join(', ')}';
