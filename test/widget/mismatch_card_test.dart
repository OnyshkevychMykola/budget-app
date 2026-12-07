import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/legacy/legacy_importer.dart';
import 'package:obr_budget/features/import/mismatch_card.dart';

void main() {
  testWidgets('lists each account whose balance differs from the old app', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: MismatchCard(
          mismatches: [BalanceMismatch(accountUid: 'a', ours: -2850200, legacy: 10209800)],
          titles: {'a': 'Готівка гривень'},
          currencies: {'a': 'UAH'},
        ),
      ),
    ));
    expect(find.textContaining('не збігаються'), findsOneWidget);
    expect(find.text('Готівка гривень'), findsOneWidget);
    expect(find.textContaining('−28\u00A0502\u00A0₴'), findsOneWidget);
    expect(find.textContaining('102\u00A0098\u00A0₴'), findsOneWidget);
  });
}
