import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/main.dart';

void main() {
  testWidgets('app starts and shows title', (t) async {
    await t.pumpWidget(const ProviderScope(child: ObrBudgetApp()));
    expect(find.text('ObrBudget'), findsWidgets);
  });
}
