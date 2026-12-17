import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/theme.dart';
import '../../app/version.dart';
import '../../core/period/period.dart';
import '../../data/backup/own_backup.dart';
import '../../data/repo/settings_repo.dart';
import '../../platform/backup_io.dart';
import 'backup_screen.dart' show kBeforeRestoreName;
import '../../providers.dart';

const _weekdays = {DateTime.monday: 'Понеділок', DateTime.sunday: 'Неділя'};
const _themes = {AppTheme.system: 'Системна', AppTheme.light: 'Світла', AppTheme.dark: 'Темна'};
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
    final sub = TextStyle(color: AppPalette.of(context).textSecondary);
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
        ListTile(
          title: const Text('Тема'),
          subtitle: Text(_themes[prefs.theme]!, style: sub),
          onTap: () async {
            final v = await _choose(context, 'Тема', _themes);
            if (v != null) await repo.setTheme(v);
          },
        ),
        const Divider(height: 1),
        ListTile(
          title: const Text('Синхронізація'),
          subtitle: Text(ref.watch(syncControllerProvider).user?.email ?? 'Вимкнено', style: sub),
          onTap: () => context.push('/settings/sync'),
        ),
        ListTile(
          title: const Text('ШІ-помічник'),
          subtitle: Text(ref.watch(aiEnabledProvider) ? 'Увімкнено' : 'Вимкнено', style: sub),
          onTap: () => context.push('/settings/ai'),
        ),
        ListTile(title: const Text('Курси валют'), onTap: () => context.push('/settings/rates')),
        ListTile(title: const Text('Імпорт з бекапу'), onTap: () => context.push('/import')),
        ListTile(title: const Text('Резервна копія'), onTap: () => context.push('/settings/backup')),
        const Divider(height: 1),
        ListTile(
          title: const Text('Видалити всі дані', style: TextStyle(color: AppColors.error)),
          onTap: () async {
            final signedIn = ref.read(syncControllerProvider).user != null;
            if (await showDialog<bool>(context: context, builder: (_) => _DeleteAllDialog(signedIn: signedIn)) != true) {
              return;
            }
            // Stop syncing first so the wipe is not pushed; the cloud copy stays.
            if (signedIn) await ref.read(syncControllerProvider.notifier).signOut(forgetKey: true);
            await deleteAllData(ref.read(databaseProvider));
            // The undo snapshot is a full copy of the data: wipe it too.
            final undo = File('${(await ref.read(backupIoProvider).docsDir()).path}/$kBeforeRestoreName');
            if (undo.existsSync()) undo.deleteSync();
            if (context.mounted) context.go('/');
          },
        ),
        const Divider(height: 1),
        Padding(
          padding: EdgeInsets.all(16),
          child: Text('Версія $kAppVersion', style: sub),
        ),
      ]),
    );
  }
}

/// Asks to type `ВИДАЛИТИ` before wiping everything.
class _DeleteAllDialog extends StatefulWidget {
  const _DeleteAllDialog({required this.signedIn});
  final bool signedIn;

  @override
  State<_DeleteAllDialog> createState() => _DeleteAllDialogState();
}

class _DeleteAllDialogState extends State<_DeleteAllDialog> {
  final _word = TextEditingController();

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Видалити всі дані?'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Усі рахунки, операції та налаштування на цьому телефоні буде видалено.'
              '${widget.signedIn ? ' Дані в хмарі залишаться.' : ''} Щоб підтвердити, введіть ВИДАЛИТИ.'),
          TextField(key: const Key('confirm-word'), controller: _word, onChanged: (_) => setState(() {})),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('НІ')),
          TextButton(
            onPressed: _word.text.trim() == 'ВИДАЛИТИ' ? () => Navigator.pop(context, true) : null,
            child: const Text('ТАК'),
          ),
        ],
      );
}
