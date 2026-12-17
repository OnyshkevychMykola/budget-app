import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/ai/ai_entry.dart';
import '../../providers.dart';

/// One phrase in, a [TxnPrefill] out (popped); errors stay in the dialog.
class AiEntryDialog extends ConsumerStatefulWidget {
  const AiEntryDialog({super.key});

  @override
  ConsumerState<AiEntryDialog> createState() => _AiEntryDialogState();
}

class _AiEntryDialogState extends ConsumerState<AiEntryDialog> {
  final _phrase = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  Future<void> _parse() async {
    final phrase = _phrase.text.trim();
    if (phrase.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final key = await ref.read(aiKeyStoreProvider).read();
      final summary = await ref.read(balancesProvider.future);
      final cats = [
        ...await ref.read(categoriesRepoProvider).watchByType('Expense').first,
        ...await ref.read(categoriesRepoProvider).watchByType('Income').first,
      ];
      final prefill = await AiEntryService(ref.read(httpClientProvider), key ?? '').parse(phrase,
          today: ref.read(todayProvider)(), accounts: [for (final a in summary.accounts) a.$1], categories: cats);
      if (mounted) Navigator.pop(context, prefill);
    } on AiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Швидке введення'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            key: const Key('ai-phrase'),
            controller: _phrase,
            autofocus: true,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _parse(),
            decoration: const InputDecoration(hintText: 'Наприклад: кава 85 з картки'),
          ),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: AppColors.error)),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Скасувати')),
          TextButton(onPressed: _busy ? null : _parse, child: const Text('Розібрати')),
        ],
      );
}
