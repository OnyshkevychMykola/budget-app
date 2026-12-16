import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/currency.dart';
import '../../data/db/app_database.dart';
import '../../data/repo/rates_service.dart';
import '../../data/repo/settings_repo.dart';
import '../../providers.dart';

final _ratesProvider = StreamProvider<List<Rate>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.rates)..where((r) => r.toCode.equals('UAH'))).watch().map((l) => l.toList()
    ..sort((a, b) {
      final ca = a.fromCode.startsWith('ct:') ? 1 : 0, cb = b.fromCode.startsWith('ct:') ? 1 : 0;
      return ca != cb ? ca - cb : a.fromCode.compareTo(b.fromCode);
    }));
});

String _sourceLabel(Rate r) => switch (r.source) {
      'manual' => 'Вручну',
      'import' => 'З бекапу',
      _ => r.fromCode.startsWith('ct:') ? 'CoinGecko' : 'НБУ',
    };

String _code(String c) => CurrencyRegistry.of(c).symbol == c || !c.startsWith('ct:') ? c : c.substring(3);

/// `41,5`, `3 485 608` (NBSP groups, comma decimal).
String _formatRate(double v) {
  final s = v >= 1000 ? v.round().toString() : v.toStringAsFixed(4).replaceFirst(RegExp(r'0{1,2}$'), '');
  final parts = s.split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '\u00A0');
  return parts.length > 1 ? '$whole,${parts[1]}' : whole;
}

class RatesScreen extends ConsumerStatefulWidget {
  const RatesScreen({super.key});

  @override
  ConsumerState<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends ConsumerState<RatesScreen> {
  bool _busy = false;

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    final res = await ref.read(ratesServiceProvider).refresh(force: true);
    if (!mounted) return;
    setState(() => _busy = false);
    if (res == RefreshResult.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не вдалося оновити курси'), backgroundColor: AppColors.error));
    }
  }

  Future<void> _edit(Rate r) async {
    final ctrl = TextEditingController(text: _formatRate(r.value).replaceAll('\u00A0', ''));
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Курс ${_code(r.fromCode)} → UAH'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          if (r.source == 'manual')
            TextButton(onPressed: () => Navigator.pop(ctx, 'reset'), child: const Text('СКИНУТИ')),
          TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('СКАСУВАТИ')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('ЗБЕРЕГТИ')),
        ],
      ),
    );
    final text = ctrl.text;
    if (!mounted || action == null) return;
    final svc = ref.read(ratesServiceProvider);
    if (action == 'reset') {
      await svc.resetManual(r.fromCode);
    } else {
      final v = double.tryParse(text.trim().replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
      if (v == null || v <= 0) return;
      await svc.setManual(r.fromCode, v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rates = ref.watch(_ratesProvider);
    final settings = ref.watch(settingsProvider).value;
    final updated = DateTime.tryParse(settings?[SettingsRepo.ratesUpdatedAtKey] ?? '');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Курси валют'),
        actions: [TextButton(onPressed: _busy ? null : _refresh, child: const Text('Оновити'))],
      ),
      body: rates.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Помилка: $e')),
        data: (list) => ListView(
          children: [
            if (updated != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Оновлено ${DateFormat("dd.MM.yyyy 'о' HH:mm").format(updated.toLocal())}',
                  style: TextStyle(fontSize: 14, color: AppPalette.of(context).textSecondary),
                ),
              ),
            for (final r in list)
              ListTile(
                title: Text(_code(r.fromCode)),
                subtitle: Text(_sourceLabel(r)),
                trailing: Text(_formatRate(r.value), style: const TextStyle(fontSize: 16)),
                onTap: () => _edit(r),
              ),
          ],
        ),
      ),
    );
  }
}
