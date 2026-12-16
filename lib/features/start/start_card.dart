import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/repo/defaults.dart';
import '../../providers.dart';

/// Empty-database state: import the old backup or start from scratch.
class StartCard extends ConsumerStatefulWidget {
  const StartCard({super.key});

  @override
  ConsumerState<StartCard> createState() => _StartCardState();
}

class _StartCardState extends ConsumerState<StartCard> {
  bool _busy = false;

  Future<void> _fresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await seedFreshStart(ref.read(databaseProvider));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Ще немає рахунків', style: TextStyle(fontSize: 22, color: AppPalette.of(context).text)),
            const SizedBox(height: 32),
            FilledButton(onPressed: () => context.push('/import'), child: const Text('Імпортувати з бекапу')),
            const SizedBox(height: 12),
            TextButton(onPressed: _busy ? null : _fresh, child: const Text('Почати з нуля')),
          ],
        ),
      ),
    );
  }
}
