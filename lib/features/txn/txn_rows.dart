import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/labels.dart';
import '../../data/db/app_database.dart';

/// Transactions as the old app lists them (UI-SPEC §3A «Список
/// транзакцій»): day groups, newest first, one light card per day; or one
/// flat card sorted by amount when [byAmount].
class TxnRows extends StatelessWidget {
  const TxnRows({
    super.key,
    required this.txns,
    required this.categories,
    required this.accounts,
    this.byAmount = false,
  });

  final List<Txn> txns;
  final Map<String, Category> categories;
  final Map<String, Account> accounts;
  final bool byAmount;

  @override
  Widget build(BuildContext context) {
    if (byAmount) {
      final sorted = [...txns]
        ..sort(
          (a, b) =>
              b.amountInDefaultCurrency.compareTo(a.amountInDefaultCurrency),
        );
      return _card(context, sorted);
    }
    final days = <String, List<Txn>>{};
    for (final t in txns) {
      days.putIfAbsent(t.date, () => []).add(t);
    }
    final keys = days.keys.toList()..sort((a, b) => b.compareTo(a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final d in keys) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 16, 8),
            child: Text(
              dayHeader(d),
              style: TextStyle(
                fontSize: 17,
                color: AppPalette.of(context).textSecondary,
              ),
            ),
          ),
          _card(context, days[d]!),
        ],
      ],
    );
  }

  Widget _card(BuildContext context, List<Txn> list) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: AppPalette.of(context).rowCard,
        borderRadius: BorderRadius.circular(30),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (i, t) in list.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 20, endIndent: 20),
              _row(context, t),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Txn t) {
    final c = t.categoryUid == null ? null : categories[t.categoryUid];
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: Color(c?.color ?? 0xFF8A8A8A),
        child: Icon(iconFor(c?.icon ?? 'question'), color: Colors.white),
      ),
      title: Text(
        c?.title ?? 'Без категорії',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        accounts[t.accountUid]?.title ?? 'Видалений рахунок',
        style: const TextStyle(fontSize: 16),
      ),
      trailing: Text(
        formatMoney(t.amountInAccountCurrency, t.accountCurrencyCode),
        style: TextStyle(fontSize: 18, color: AppPalette.of(context).text),
      ),
      onTap: () => context.push('/tx/${t.uid}'),
    );
  }
}
