import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../providers.dart';

/// «ШІ-помічник»: switch and the Claude API key.
class AiScreen extends ConsumerStatefulWidget {
  const AiScreen({super.key});

  @override
  ConsumerState<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends ConsumerState<AiScreen> {
  final _key = TextEditingController();

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final k = _key.text.trim();
    if (k.isEmpty) return;
    await ref.read(aiKeyStoreProvider).write(k);
    ref.invalidate(aiKeyProvider);
    _key.clear();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ключ збережено')));
  }

  Future<void> _delete() async {
    await ref.read(aiKeyStoreProvider).delete();
    ref.invalidate(aiKeyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(aiEnabledProvider);
    final hasKey = (ref.watch(aiKeyProvider).value ?? '').isNotEmpty;
    final p = AppPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ШІ-помічник')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SwitchListTile(
          key: const Key('ai-switch'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Швидке введення фразою'),
          value: enabled,
          onChanged: (v) => ref.read(settingsRepoProvider).setAiEnabled(v),
        ),
        Text(
          'Кнопка ✨ на головній: напишіть або надиктуйте «кава 85 з картки» — відкриється заповнена форма. '
          'У Claude (Anthropic) надсилаються лише фраза, дата і назви рахунків та категорій; суми й історія — ні. '
          'Модель: Claude Sonnet 5.5.',
          style: TextStyle(color: p.textSecondary),
        ),
        const SizedBox(height: 24),
        if (hasKey) ...[
          Text('Ключ збережено', style: TextStyle(color: p.text, fontSize: 16)),
          TextButton(onPressed: _delete, child: const Text('Видалити ключ')),
          const SizedBox(height: 8),
        ],
        TextField(
          key: const Key('ai-key'),
          controller: _key,
          obscureText: true,
          decoration: InputDecoration(labelText: hasKey ? 'Новий API-ключ' : 'API-ключ', hintText: 'sk-ant-…'),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _save, child: const Text('Зберегти ключ')),
      ]),
    );
  }
}
