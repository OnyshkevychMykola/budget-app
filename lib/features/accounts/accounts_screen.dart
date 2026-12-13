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
        data: (s) => s.accounts.isEmpty ? const StartCard() : _List(s),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.s);
  final AccountsSummary s;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const SizedBox(height: 24),
        const Center(child: Text('Загалом:', style: TextStyle(fontSize: 22, color: AppColors.textSecondary))),
        Center(
          child: Text(
            formatMoney(s.totalInBase, s.baseCurrency),
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600, color: AppColors.text),
          ),
        ),
        if (s.missingRates.isNotEmpty)
          Center(
            child: Text(
              missingRatesLabel(s.missingRates),
              style: const TextStyle(fontSize: 15, color: AppColors.error),
            ),
          ),
        const SizedBox(height: 24),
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
            ),
          ),
      ],
    );
  }
}

/// `без курсу: ETH, SOL` — currencies left out of the total.
String missingRatesLabel(Set<String> codes) =>
    'без курсу: ${(codes.map((c) => CurrencyRegistry.of(c).symbol).toList()..sort()).join(', ')}';
