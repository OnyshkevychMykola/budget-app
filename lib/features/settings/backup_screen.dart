import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/backup/own_backup.dart';
import '../../platform/backup_io.dart';
import '../../providers.dart';

const kBeforeRestoreName = 'obr_budget.before-restore.sqlite';

/// «Резервна копія»: own `.obrbackup` export, restore and undo.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;
  bool _canUndo = false;

  BackupIo get _io => ref.read(backupIoProvider);

  @override
  void initState() {
    super.initState();
    _checkUndo();
  }

  Future<File> _beforeRestore() async => File('${(await _io.docsDir()).path}/$kBeforeRestoreName');

  Future<void> _checkUndo() async {
    final exists = (await _beforeRestore()).existsSync();
    if (mounted) setState(() => _canUndo = exists);
  }

  void _say(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: error ? AppColors.error : null));
  }

  Future<bool> _confirm(String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
          ],
        ),
      ) ==
      true;

  /// Runs [job] with the buttons disabled; unexpected errors become a snack.
  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } on OwnBackupException catch (e) {
      _say(e.message, error: true);
    } catch (e, st) {
      debugPrint('backup failed: $e\n$st');
      _say('Не вдалося: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
      await _checkUndo();
    }
  }

  Future<void> _create() => _run(() async {
        final f = await exportBackup(ref.read(databaseProvider), await _io.tempDir(), now: DateTime.now());
        await _io.share(f);
      });

  Future<void> _restore() => _run(() async {
        if (ref.read(syncControllerProvider).user != null) {
          _say('Щоб відновити з файлу, спершу вийдіть із синхронізації.', error: true);
          return;
        }
        final bytes = await _io.pickFile();
        if (bytes == null) return;
        final validated = await readOwnBackup(bytes, await _io.tempDir());
        try {
          if (!await _confirm('Поточні дані буде замінено. Продовжити?')) return;
          await restoreBackup(ref.read(databaseProvider), validated, beforeRestore: await _beforeRestore());
          _say('Дані відновлено');
        } finally {
          if (validated.existsSync()) validated.deleteSync();
        }
      });

  Future<void> _undo() => _run(() async {
        if (!await _confirm('Повернути дані, що були до останнього відновлення?')) return;
        await undoRestore(ref.read(databaseProvider), beforeRestore: await _beforeRestore());
        _say('Відновлення скасовано');
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Резервна копія')),
      body: ListView(children: [
        ListTile(
          enabled: !_busy,
          title: const Text('Створити резервну копію'),
          subtitle: const Text('Файл .obrbackup — збережіть його в Telegram, на Диск тощо'),
          onTap: _create,
        ),
        ListTile(enabled: !_busy, title: const Text('Відновити з файлу'), onTap: _restore),
        if (_canUndo)
          ListTile(enabled: !_busy, title: const Text('Скасувати останнє відновлення'), onTap: _undo),
        if (_busy) const LinearProgressIndicator(),
      ]),
    );
  }
}
