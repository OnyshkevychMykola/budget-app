import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/labels.dart';
import '../../core/period/period.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';

/// Read-only view with copy / delete / edit (UI-SPEC §3A «Деталі транзакції»).
class TxnDetailsScreen extends ConsumerWidget {
  const TxnDetailsScreen({super.key, required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesByUidProvider).value ?? const {};
    final accounts = {for (final a in ref.watch(balancesProvider).value?.allAccounts ?? const <Account>[]) a.uid: a};
    return StreamBuilder<Txn?>(
      stream: ref.watch(txnRepoProvider).watchByUid(uid),
      builder: (context, snap) {
        final t = snap.data;
        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            title: const Text('Деталі транзакції'),
            actions: [
              if (t != null && !t.isRemoved)
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/tx/$uid/edit'),
                ),
            ],
          ),
          body: t == null
              ? const Center(child: CircularProgressIndicator())
              : _body(context, ref, t, categories[t.categoryUid], accounts[t.accountUid]),
        );
      },
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, Txn t, Category? c, Account? a) {
    Widget label(String s) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 6),
          child: Text(s, style: TextStyle(fontSize: 16, color: AppPalette.of(context).textSecondary)),
        );
    final value = TextStyle(fontSize: 20, color: AppPalette.of(context).text);
    Widget iconRow(String icon, int color, String title) => Row(children: [
          CircleAvatar(radius: 20, backgroundColor: Color(color), child: Icon(iconFor(icon), color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: value)),
        ]);
    final created = DateTime.tryParse(t.created)?.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        label('Сума'),
        Row(children: [
          Text(formatMoney(t.amountInAccountCurrency, t.accountCurrencyCode), style: value),
          if (t.amountInRealCurrency != null && t.realCurrencyCode != null) ...[
            const SizedBox(width: 8),
            Text('(', style: value),
            Text(formatMoney(t.amountInRealCurrency!, t.realCurrencyCode!), style: value),
            Text(')', style: value),
          ],
        ]),
        label('Рахунок'),
        iconRow(a?.icon ?? 'question', a?.color ?? 0xFF9BB38C, a?.title ?? 'Видалений рахунок'),
        label('Категорія'),
        iconRow(c?.icon ?? 'question', c?.color ?? 0xFF8A8A8A, c?.title ?? 'Без категорії'),
        label('Дата'),
        Text(dayHeader(t.date), style: value),
        if (t.comment.isNotEmpty) ...[label('Коментар'), Text(t.comment, style: value)],
        const SizedBox(height: 32),
        if (!t.isRemoved) ...[
          Align(alignment: Alignment.centerLeft, child: _CopyButton(uid: t.uid)),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () => _delete(context, ref, t.uid),
              child: const Text('ВИДАЛИТИ', style: TextStyle(fontSize: 20)),
            ),
          ),
        ],
        const SizedBox(height: 48),
        if (created != null)
          Text(
            'Створено ${two(created.day)}.${two(created.month)}.${created.year} о ${two(created.hour)}:${two(created.minute)}',
            style: TextStyle(fontSize: 16, color: AppPalette.of(context).textSecondary),
          ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити транзакцію?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(txnRepoProvider).remove(uid);
    if (context.mounted) context.canPop() ? context.pop() : context.go('/');
  }
}

/// «КОПІЮВАТИ» that ignores taps while a copy is being made, so a double tap
/// never creates two copies.
class _CopyButton extends ConsumerStatefulWidget {
  const _CopyButton({required this.uid});
  final String uid;

  @override
  ConsumerState<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends ConsumerState<_CopyButton> {
  bool _busy = false;

  Future<void> _copy() async {
    if (_busy) return;
    setState(() => _busy = true);
    final copy = await ref.read(txnRepoProvider).duplicate(widget.uid, date: isoDate(ref.read(todayProvider)()));
    if (mounted) context.pushReplacement('/tx/$copy');
  }

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: _busy ? null : _copy,
        child: const Text('КОПІЮВАТИ', style: TextStyle(fontSize: 20)),
      );
}
