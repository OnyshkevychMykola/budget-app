import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/period.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';
import 'txn_rows.dart';

/// One category's transactions in a period (UI-SPEC §3A «екран категорії»).
class CategoryTxnsScreen extends ConsumerWidget {
  const CategoryTxnsScreen({super.key, required this.categoryUid, required this.type, required this.period});
  final String categoryUid;
  final String type;
  final Period period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesByUidProvider).value ?? const {};
    final summary = ref.watch(balancesProvider).value;
    final accounts = {for (final a in summary?.allAccounts ?? const <Account>[]) a.uid: a};
    final stream = ref.watch(txnRepoProvider).watchBetween(period, type: type, categoryUid: categoryUid);
    return StreamBuilder<List<Txn>>(
      stream: stream,
      builder: (context, snap) {
        final txns = snap.data ?? const <Txn>[];
        final total = txns.fold<int>(0, (a, t) => a + t.amountInDefaultCurrency);
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 96,
            title: Column(mainAxisSize: MainAxisSize.min, children: [
              Text((categories[categoryUid]?.title ?? '').toUpperCase(), style: const TextStyle(fontSize: 22)),
              Text(formatMoney(total, summary?.baseCurrency ?? 'UAH'),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
            ]),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 48),
            children: [
              if (txns.isEmpty)
                Padding(
                  padding: EdgeInsets.all(48),
                  child: Text('За вибраний період не було транзакцій',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: AppPalette.of(context).textSecondary)),
                )
              else
                TxnRows(txns: txns, categories: categories, accounts: accounts),
            ],
          ),
        );
      },
    );
  }
}
