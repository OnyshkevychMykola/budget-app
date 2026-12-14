import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/theme.dart';
import '../../app/version.dart';
import '../../core/period/period.dart';
import '../../data/repo/settings_repo.dart';
import '../../providers.dart';

const _weekdays = {DateTime.monday: 'Понеділок', DateTime.sunday: 'Неділя'};
const _periods = {
  PeriodKind.day: 'День',
  PeriodKind.week: 'Тиждень',
  PeriodKind.month: 'Місяць',
  PeriodKind.year: 'Рік',
};

/// «Налаштування» (UI-SPEC §3.11, subset).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<T?> _choose<T>(BuildContext context, String title, Map<T, String> options) => showDialog<T>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(title),
          children: [
            for (final e in options.entries)
              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, e.key), child: Text(e.value)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider) ?? const Prefs();
    final repo = ref.watch(settingsRepoProvider);
    const sub = TextStyle(color: AppColors.textSecondary);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Налаштування')),
      body: ListView(children: [
        const ListTile(
          enabled: false,
          title: Text('Основна валюта'),
          subtitle: Text('UAH'),
        ),
        ListTile(
          title: const Text('Перший день тижня'),
          subtitle: Text(_weekdays[prefs.firstWeekday] ?? 'Понеділок', style: sub),
          onTap: () async {
            final v = await _choose(context, 'Перший день тижня', _weekdays);
            if (v != null) await repo.setFirstWeekday(v);
          },
        ),
        ListTile(
          title: const Text('Період за замовчуванням'),
          subtitle: Text(_periods[prefs.defaultPeriod]!, style: sub),
          onTap: () async {
            final v = await _choose(context, 'Період за замовчуванням', _periods);
            if (v != null) await repo.setDefaultPeriod(v);
          },
        ),
        const Divider(height: 1),
        ListTile(title: const Text('Курси валют'), onTap: () => context.push('/settings/rates')),
        ListTile(title: const Text('Імпорт з бекапу'), onTap: () => context.push('/import')),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Версія $kAppVersion', style: sub),
        ),
      ]),
    );
  }
}
