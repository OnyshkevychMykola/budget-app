import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';

import '../support/app.dart';
import '../support/settle.dart';

void main() {
  testWidgets('drawer lists the sections and navigates', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(t, db);
    await t.tap(find.byIcon(Icons.menu));
    await t.pump();
    await t.pump(const Duration(seconds: 1)); // drawer slide-in
    Finder inDrawer(String text) => find.descendant(of: find.byType(Drawer), matching: find.text(text));
    expect(inDrawer('ObrBudget'), findsOneWidget);
    expect(inDrawer('Головна'), findsOneWidget);
    expect(inDrawer('Рахунки'), findsOneWidget);
    expect(inDrawer('Імпорт з бекапу'), findsOneWidget);
    await t.tap(inDrawer('Рахунки'));
    await t.pump();
    await t.pump(const Duration(seconds: 1)); // drawer closes, page transition
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Рахунки')), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('screens are in Ukrainian (date picker locale)', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(t, db);
    final ctx = t.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(ctx).languageCode, 'uk');
    await disposeApp(t, db);
  });
}
