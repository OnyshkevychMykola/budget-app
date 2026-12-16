import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../data/legacy/legacy_importer.dart';

/// Warns about accounts whose imported balance differs from what the old
/// app showed (its `account_balance` cache).
class MismatchCard extends StatelessWidget {
  const MismatchCard({super.key, required this.mismatches});

  final List<BalanceMismatch> mismatches;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppPalette.of(context).warnCard,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Баланси цих рахунків не збігаються зі старим застосунком:',
              style: TextStyle(color: AppColors.error, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            for (final m in mismatches)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(m.title),
                subtitle: Text('тут ${formatMoney(m.ours, m.currencyCode)} · було ${formatMoney(m.legacy, m.currencyCode)}'),
              ),
          ],
        ),
      ),
    );
  }
}
