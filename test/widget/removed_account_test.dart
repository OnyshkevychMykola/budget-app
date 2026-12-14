import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';

const nb = '\u00A0';

/// Transactions of a deleted account stay in history.
void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await seedAccount(db, 'card', 'UAH', title: 'Картка');
      await seedAccount(db, 'gone', 'UAH', title: 'Старий');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      await seedTxn(db, 'x', 'Expense', 'gone', 'cafe', '2026-12-07', 5000);
      await db.customStatement("update accounts set is_removed = 1 where uid = 'gone'");
    });
    usePhoneSize(t, height: 1200);
    await pumpApp(t, db, location: location, overrides: [today]);
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('list row names the deleted account', (t) async {
    await open(t, '/transactions');
    expect(find.text('Видалений рахунок'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('details name the deleted account', (t) async {
    await open(t, '/tx/x');
    expect(find.text('Видалений рахунок'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('home statistics keep the transaction', (t) async {
    await open(t, '/');
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('50$nb₴'), findsWidgets);
    await disposeApp(t, db);
  });
}
