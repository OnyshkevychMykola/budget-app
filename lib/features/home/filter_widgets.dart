import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/labels.dart';
import '../../core/period/period.dart';
import '../../providers.dart';
import 'home_state.dart';

/// Filter controls shared by the home screen and the transaction list.
/// Each screen passes its own filter provider.

class TypeTabs extends StatelessWidget {
  const TypeTabs({super.key, required this.type, required this.onChanged});
  final String type;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String value, String label) {
      final on = type == value;
      // Underline only as wide as the label, so it never crosses the
      // rounded corners of the app bar (UI-SPEC §1).
      return Expanded(
        child: InkWell(
          onTap: () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Center(
              child: Container(
                key: on ? const Key('type-underline') : null,
                padding: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: on ? Colors.white : Colors.transparent, width: 3)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      style: TextStyle(
                          color: on ? Colors.white : const Color(0xFFCDDED4), fontSize: 22, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(children: [tab('Expense', 'ВИТРАТИ'), tab('Income', 'ДОХІД')]);
  }
}

class PeriodTabs extends ConsumerWidget {
  const PeriodTabs({super.key, required this.filter, required this.provider});
  final HomeFilter filter;
  final NotifierProvider<HomeFilterNotifier, HomeFilter> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(provider.notifier);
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
                        color: on ? AppPalette.of(context).accentText : AppPalette.of(context).textSecondary,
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

/// `‹ label ›` under the period tabs; `›` only for periods already over.
class PeriodNavigator extends ConsumerWidget {
  const PeriodNavigator({super.key, required this.filter, required this.provider});
  final HomeFilter filter;
  final NotifierProvider<HomeFilterNotifier, HomeFilter> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(provider.notifier);
    final today = isoDate(ref.read(todayProvider)());
    final p = filter.period;
    final canMove = filter.kind != null;
    final showNext = canMove && p.to.compareTo(today) < 0;
    return Row(children: [
      SizedBox(
        width: 48,
        child: canMove
            ? IconButton(icon: Icon(Icons.chevron_left, color: AppPalette.of(context).textSecondary), onPressed: () => n.shift(-1))
            : null,
      ),
      Expanded(
        child: Text(periodLabel(filter.kind, p),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: AppPalette.of(context).text, decoration: TextDecoration.underline)),
      ),
      SizedBox(
        width: 48,
        child: showNext
            ? IconButton(icon: Icon(Icons.chevron_right, color: AppPalette.of(context).textSecondary), onPressed: () => n.shift(1))
            : null,
      ),
    ]);
  }
}

/// «Виберіть рахунок»: pops `(true, uid)` on ВИБРАТИ (uid null = «Загалом»).
class AccountPickerDialog extends StatefulWidget {
  const AccountPickerDialog({super.key, required this.summary, required this.current});
  final AccountsSummary summary;
  final String? current;

  @override
  State<AccountPickerDialog> createState() => AccountPickerDialogState();
}

class AccountPickerDialogState extends State<AccountPickerDialog> {
  late String? _sel = widget.current;

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    Widget option(String? uid, String title, String amount) => ListTile(
          selected: _sel == uid,
          selectedColor: AppPalette.of(context).accentText,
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
