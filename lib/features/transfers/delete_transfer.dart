import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';

/// Asks «Видалити переказ?» and soft-deletes the transfer on ТАК, which
/// returns the amounts to both accounts. Returns true when deleted.
Future<bool> confirmDeleteTransfer(BuildContext context, WidgetRef ref, String uid) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Видалити переказ?'),
      content: const Text('Суми повернуться на обидва рахунки.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
      ],
    ),
  );
  if (ok != true) return false;
  await ref.read(transferRepoProvider).remove(uid);
  return true;
}
