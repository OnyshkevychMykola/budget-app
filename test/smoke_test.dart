import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';

import 'support/app.dart';

void main() {
  testWidgets('app starts on home with the navigation drawer', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(t, db);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    await disposeApp(t, db);
  });
}
