import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../core/period/period.dart';
import '../../core/schedule/schedule.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';

/// `YYYY-MM-DD` → `DD.MM.YYYY`.
String dmy(String iso) => '${iso.substring(8)}.${iso.substring(5, 7)}.${iso.substring(0, 4)}';

/// The next occurrence not yet booked: after [Reminder.lastAddedDate] and on
/// or after [today]. Null when the schedule is finished or unreadable.
String? nextDue(Reminder r, DateTime today) {
  final dayBefore = isoDate(DateTime(today.year, today.month, today.day - 1));
  final last = r.lastAddedDate;
  final after = last != null && last.compareTo(dayBefore) > 0 ? last : dayBefore;
  try {
    return nextOccurrence(r.startDate, Frequency.fromStored(r.period), after: after, endDate: r.endDate);
  } on ArgumentError {
    return null;
  }
}

/// «Регулярні платежі» (UI-SPEC §3.9).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider)();
    final cats = ref.watch(categoriesByUidProvider).value ?? const <String, Category>{};
    final repo = ref.watch(remindersRepoProvider);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Регулярні платежі')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Новий платіж',
        onPressed: () => context.push('/reminders/new'),
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: StreamBuilder<List<Reminder>>(
        stream: repo.watchAll(today: isoDate(today)),
        builder: (context, snap) {
          final list = snap.data;
          if (list == null) return const Center(child: CircularProgressIndicator());
          if (list.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(AppIcons.repeat, size: 96, color: AppPalette.of(context).textSecondary),
                SizedBox(height: 16),
                Text('Додайте регулярний платіж', style: TextStyle(fontSize: 18, color: AppPalette.of(context).textSecondary)),
              ]),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final r in list)
                _ReminderTile(
                  reminder: r,
                  category: cats[r.categoryUid],
                  next: nextDue(r, today),
                  onEnabled: (v) => repo.setEnabled(r.uid, v),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder, required this.category, required this.next, required this.onEnabled});
  final Reminder reminder;
  final Category? category;
  final String? next;
  final ValueChanged<bool> onEnabled;

  @override
  Widget build(BuildContext context) {
    final r = reminder;
    final c = category;
    final amount = r.amount, currency = r.currencyCode;
    return ListTile(
      onTap: () => context.push('/reminders/${r.uid}/edit'),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: c != null ? Color(c.color) : AppPalette.of(context).textSecondary,
        child: Icon(c != null ? iconFor(c.icon) : AppIcons.repeat, color: Colors.white),
      ),
      title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (amount != null && currency != null)
          Text(formatMoney(amount, currency),
              style: TextStyle(color: r.type == 'Income' ? AppColors.primary : AppPalette.of(context).text)),
        Text(next != null ? 'наступний: ${dmy(next!)}' : 'завершено',
            style: TextStyle(color: AppPalette.of(context).textSecondary)),
      ]),
      trailing: Switch(value: r.enabled, onChanged: onEnabled),
    );
  }
}
