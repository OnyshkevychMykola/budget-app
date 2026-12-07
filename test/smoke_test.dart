import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/main.dart';
import 'package:obr_budget/providers.dart';

import 'support/settle.dart';

void main() {
  testWidgets('app starts on the accounts screen', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await t.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const ObrBudgetApp(),
    ));
    await settleDb(t);
    expect(find.text('Рахунки'), findsOneWidget);
    await disposeDb(t, db.close);
  });
}
