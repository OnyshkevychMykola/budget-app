import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/main.dart';
import 'package:obr_budget/providers.dart';

import 'settle.dart';

/// [httpClient] replaces the default always-HTTP-500 client.
/// Pumps the whole app on [location] over [db] and waits for the DB.
Future<void> pumpApp(WidgetTester t, AppDatabase db, {String location = '/', List overrides = const [], http.Client? httpClient}) async {
  await t.pumpWidget(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      // Never touch the network from tests: the start-up refresh just fails.
      httpClientProvider.overrideWithValue(httpClient ?? MockClient((_) async => http.Response('', 500))),
      ...overrides,
    ],
    child: ObrBudgetApp(initialLocation: location),
  ));
  await settleDb(t);
}

Future<void> disposeApp(WidgetTester t, AppDatabase db) => disposeDb(t, db.close);

/// Phone-like logical screen (Redmi Note 7 ≈ 393×851 dp, taller for forms).
void usePhoneSize(WidgetTester t, {double width = 400, double height = 1000}) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, height);
  addTearDown(t.view.reset);
}
