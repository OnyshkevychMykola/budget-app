import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

/// Counts SELECTs that read the transactions table.
class _TxnSelects extends QueryInterceptor {
  int count = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor executor, String statement, List<Object?> args) {
    if (statement.contains('"txns"')) count++;
    return executor.runSelect(statement, args);
  }
}

/// Screens keep one drift stream across rebuilds instead of re-querying.
void main() {
  late AppDatabase db;
  late _TxnSelects selects;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location) async {
    selects = _TxnSelects();
    db = AppDatabase(NativeDatabase.memory().interceptWith(selects));
    await t.runAsync(() => seedHomeData(db));
    usePhoneSize(t, height: 1200);
    await pumpApp(t, db, location: location, overrides: [today]);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  testWidgets('typing a search does not re-run the list query', (t) async {
    await open(t, '/transactions');
    await t.tap(find.byTooltip('Пошук'));
    await t.pump();
    await settleDb(t);
    final before = selects.count;
    for (final q in ['о', 'об', 'обі']) {
      await t.enterText(find.byKey(const Key('search')), q);
      await t.pump();
      await settleDb(t);
    }
    expect(selects.count, before);
    await disposeApp(t, db);
  });

  testWidgets('details screen does not re-query when other data changes', (t) async {
    await open(t, '/tx/b');
    final before = selects.count;
    // A category edit rebuilds the screen through categoriesByUidProvider.
    await t.runAsync(() => db.customStatement("update categories set title = 'Ресторани' where uid = 'cafe'"));
    db.markTablesUpdated([db.categories]);
    await settleDb(t);
    expect(find.text('Ресторани'), findsOneWidget);
    expect(selects.count, before);
    await disposeApp(t, db);
  });
}
