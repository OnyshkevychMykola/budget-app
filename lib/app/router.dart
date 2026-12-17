import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/accounts/account_form_screen.dart';
import '../features/accounts/accounts_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/categories/category_form_screen.dart';
import '../features/charts/charts_screen.dart';
import '../features/home/home_screen.dart';
import '../features/import/import_screen.dart';
import '../features/reminders/reminder_form_screen.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/settings/ai_screen.dart';
import '../features/settings/backup_screen.dart';
import '../features/settings/rates_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/sync_screen.dart';
import '../core/period/period.dart';
import '../data/ai/ai_entry.dart';
import '../features/transfers/transfer_form_screen.dart';
import '../features/transfers/transfer_history_screen.dart';
import '../features/txn/calculator_screen.dart';
import '../features/txn/category_txns_screen.dart';
import '../features/txn/txn_details_screen.dart';
import '../features/txn/txn_form_screen.dart';
import '../features/txn/txn_list_screen.dart';
import 'app_drawer.dart';

/// Stand-in for screens later tasks of Plan 2 replace.
class SoonScreen extends StatelessWidget {
  const SoonScreen({super.key, required this.title, this.topLevel = false});
  final String title;
  final bool topLevel;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        drawer: topLevel ? const AppDrawer() : null,
        body: const Center(child: Text('Скоро')),
      );
}

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/accounts', builder: (_, _) => const AccountsScreen()),
        GoRoute(path: '/charts', builder: (_, _) => const ChartsScreen()),
        GoRoute(path: '/accounts/new', builder: (_, _) => const AccountFormScreen()),
        GoRoute(path: '/accounts/:uid/edit', builder: (_, st) => AccountFormScreen(editUid: st.pathParameters['uid'])),
        GoRoute(path: '/categories', builder: (_, _) => const CategoriesScreen()),
        GoRoute(
            path: '/categories/new',
            builder: (_, st) => CategoryFormScreen(initialType: st.uri.queryParameters['type'] ?? 'Expense')),
        GoRoute(
            path: '/categories/:uid/edit',
            builder: (_, st) => CategoryFormScreen(editUid: st.pathParameters['uid'])),
        GoRoute(path: '/reminders', builder: (_, _) => const RemindersScreen()),
        GoRoute(path: '/reminders/new', builder: (_, _) => const ReminderFormScreen()),
        GoRoute(path: '/reminders/:uid/edit', builder: (_, st) => ReminderFormScreen(editUid: st.pathParameters['uid'])),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(path: '/settings/ai', builder: (_, _) => const AiScreen()),
        GoRoute(path: '/settings/backup', builder: (_, _) => const BackupScreen()),
        GoRoute(path: '/settings/sync', builder: (_, _) => const SyncScreen()),
        GoRoute(path: '/settings/rates', builder: (_, _) => const RatesScreen()),
        GoRoute(path: '/import', builder: (_, _) => const ImportScreen()),
        GoRoute(path: '/transactions', builder: (_, _) => const TxnListScreen()),
        GoRoute(
            path: '/tx/new',
            builder: (_, st) {
              final prefill = st.extra is TxnPrefill ? st.extra! as TxnPrefill : null;
              return TxnFormScreen(
                  initialType: prefill?.type ?? st.uri.queryParameters['type'] ?? 'Expense',
                  accountUid: prefill?.accountUid ?? st.uri.queryParameters['account'],
                  prefill: prefill);
            }),
        GoRoute(path: '/tx/:uid', builder: (_, st) => TxnDetailsScreen(uid: st.pathParameters['uid']!)),
        GoRoute(path: '/tx/:uid/edit', builder: (_, st) => TxnFormScreen(editUid: st.pathParameters['uid'])),
        GoRoute(
            path: '/category/:uid',
            builder: (_, st) => CategoryTxnsScreen(
                categoryUid: st.pathParameters['uid']!,
                type: st.uri.queryParameters['type'] ?? 'Expense',
                period: Period(st.uri.queryParameters['from']!, st.uri.queryParameters['to']!))),
        GoRoute(path: '/transfers', builder: (_, _) => const TransferHistoryScreen()),
        GoRoute(path: '/transfers/new', builder: (_, _) => const TransferFormScreen()),
        GoRoute(path: '/transfers/:uid/edit', builder: (_, st) => TransferFormScreen(editUid: st.pathParameters['uid'])),
        GoRoute(
            path: '/calculator',
            builder: (_, st) => CalculatorScreen(
                currencyCode: st.uri.queryParameters['currency'] ?? 'UAH',
                initial: int.tryParse(st.uri.queryParameters['value'] ?? ''))),
      ],
    );
