import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/main.dart';
import 'package:obr_budget/providers.dart';

import 'settle.dart';

/// Pumps the whole app on [location] over [db] and waits for the DB.
Future<void> pumpApp(WidgetTester t, AppDatabase db, {String location = '/', List overrides = const []}) async {
  await t.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db), ...overrides],
    child: ObrBudgetApp(initialLocation: location),
  ));
  await settleDb(t);
}

Future<void> disposeApp(WidgetTester t, AppDatabase db) => disposeDb(t, db.close);
