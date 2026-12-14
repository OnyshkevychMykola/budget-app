import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../data/legacy/legacy_importer.dart';
import '../../data/legacy/legacy_reader.dart';
import '../../providers.dart';
import '../accounts/accounts_screen.dart' show missingRatesLabel;
import 'mismatch_card.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  bool _busy = false;
  String? _error;
  LegacyBackup? _backup;
  ImportPreview? _preview;
  ImportResult? _result;

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Виберіть .mmbackup');
    if (file == null) return;
    await _run(() async {
      final Uint8List bytes = await file.xFile.readAsBytes();
      // Do not leave a copy of the owner's backup in the app cache.
      await FilePicker.clearTemporaryFiles();
      // Unzip + SQLite reads off the UI thread.
      final tmp = Directory.systemTemp;
      final backup = await Isolate.run(() => readLegacyBackup(bytes, tempDir: tmp));
      final preview = await LegacyImporter(ref.read(databaseProvider)).preview(backup);
      setState(() {
        _backup = backup;
        _preview = preview;
        _result = null;
      });
    });
  }

  Future<void> _apply() => _run(() async {
        final r = await LegacyImporter(ref.read(databaseProvider)).apply(_backup!);
        setState(() => _result = r);
      });

  Future<void> _run(Future<void> Function() body) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await body();
    } on LegacyBackupException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Не вдалося імпортувати: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Імпорт з бекапу')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (_error != null)
            Card(
              color: const Color(0xFFFFEBE5),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 16)),
              ),
            ),
          if (_result != null) ..._resultView(_result!) else if (_preview != null) ..._previewView(_preview!)
          else ...[
            const SizedBox(height: 24),
            const Text(
              'Виберіть файл .mmbackup, експортований зі старого застосунку '
              '(Налаштування → Дані та зберігання → Резервне копіювання).',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 24),
          if (_result == null)
            Center(
              child: FilledButton(
                onPressed: _busy ? null : _pick,
                child: Text(_preview == null ? 'Вибрати файл .mmbackup' : 'Вибрати інший файл'),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _previewView(ImportPreview p) => [
        const Text('Знайдено в бекапі', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        _row('Рахунків', p.newAccounts, p.existingAccounts),
        _row('Категорій', p.newCategories, p.existingCategories),
        _row('Операцій', p.newTxns, p.existingTxns),
        _row('Переказів', p.newTransfers, p.existingTransfers),
        if (p.skippedWithoutAccount > 0)
          ListTile(title: const Text('Без рахунку (буде пропущено)'), trailing: Text('${p.skippedWithoutAccount}')),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(onPressed: _busy ? null : _apply, child: const Text('Імпортувати')),
        ),
      ];

  Widget _row(String label, int fresh, int existing) =>
      ListTile(title: Text(label), trailing: Text('$fresh нових / $existing вже є'));

  List<Widget> _resultView(ImportResult r) {
    final summary = ref.watch(balancesProvider).value;
    return [
      const Text('Імпорт завершено', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      if (r.mismatches.isNotEmpty)
        MismatchCard(mismatches: r.mismatches)
      else
        const Text('Баланси збігаються зі старим застосунком.', style: TextStyle(color: AppColors.accentText)),
      const SizedBox(height: 8),
      if (summary != null) ...[
        for (final (a, balance) in summary.accounts)
          ListTile(title: Text(a.title), trailing: Text(formatMoney(balance, a.currencyCode))),
        const Divider(),
        ListTile(
          title: const Text('Загалом', style: TextStyle(fontWeight: FontWeight.w600)),
          trailing: Text(formatMoney(summary.totalInBase, summary.baseCurrency),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: summary.missingRates.isEmpty
              ? null
              : Text(missingRatesLabel(summary.missingRates), style: const TextStyle(color: AppColors.error)),
        ),
      ],
      const SizedBox(height: 16),
      Center(child: FilledButton(onPressed: () => context.go('/accounts'), child: const Text('Готово'))),
    ];
  }
}
