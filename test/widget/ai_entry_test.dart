import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/ai/ai_key_store.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  late MemoryAiKeyStore keys;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  /// Claude answers [fields] (or [status]); everything else (rates) fails.
  http.Client claude({Map<String, Object?>? fields, int status = 200}) => MockClient((r) async {
        if (r.url.host != 'api.anthropic.com') return http.Response('', 500);
        if (status != 200) return http.Response('{}', status);
        return http.Response(
            jsonEncode({
              'stop_reason': 'end_turn',
              'content': [
                {'type': 'text', 'text': jsonEncode(fields)},
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      });

  Future<void> open(WidgetTester t, String location, {bool enabled = false, http.Client? client}) async {
    db = AppDatabase(NativeDatabase.memory());
    keys = MemoryAiKeyStore();
    await t.runAsync(() async {
      await seedHomeData(db);
      if (enabled) {
        await db.into(db.settings).insert(SettingsCompanion.insert(key: 'ai.enabled', value: '1'));
        await keys.write('sk-test');
      }
    });
    usePhoneSize(t, height: 1400);
    await pumpApp(t, db,
        location: location, httpClient: client, overrides: [today, aiKeyStoreProvider.overrideWithValue(keys)]);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pump();
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  testWidgets('the button appears once the assistant is on and a key is saved', (t) async {
    await open(t, '/');
    expect(find.byTooltip('Швидке введення'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await pumpApp(t, db, location: '/settings', overrides: [today, aiKeyStoreProvider.overrideWithValue(keys)]);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
    await tap(t, find.text('ШІ-помічник'));
    expect(find.textContaining('Claude Sonnet 5.5'), findsOneWidget);
    await tap(t, find.byKey(const Key('ai-switch')));
    await t.enterText(find.byKey(const Key('ai-key')), 'sk-ant-xyz');
    await tap(t, find.text('Зберегти ключ'));
    expect(await t.runAsync(() => keys.read()), 'sk-ant-xyz');
    expect(find.text('Ключ збережено'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await pumpApp(t, db, overrides: [today, aiKeyStoreProvider.overrideWithValue(keys)]);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
    expect(find.byTooltip('Швидке введення'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('a phrase opens a prefilled form; nothing is saved before Додати', (t) async {
    await open(t, '/',
        enabled: true,
        client: claude(fields: {
          'type': 'Expense', 'amount': '85', 'currency': null, 'account': 'Картка', 'category': 'Кафе',
          'date': '2026-12-06', 'comment': 'лате',
        }));
    await tap(t, find.byTooltip('Швидке введення'));
    await t.enterText(find.byKey(const Key('ai-phrase')), 'лате 85 вчора з картки');
    await tap(t, find.text('Розібрати'));
    expect(find.text('Додати транзакції'), findsOneWidget);
    expect(find.widgetWithText(TextField, '85'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'лате'), findsOneWidget);
    expect(find.text('Картка'), findsOneWidget);
    expect((await t.runAsync(() => db.select(db.txns).get()))!, hasLength(5), reason: 'not saved yet');
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    final added = (await t.runAsync(() => db.select(db.txns).get()))!.where((x) => x.comment == 'лате').single;
    expect(added.amountInAccountCurrency, 8500);
    expect(added.categoryUid, 'cafe');
    expect(added.date, '2026-12-06');
    await disposeApp(t, db);
  });

  testWidgets('an error stays in the dialog', (t) async {
    await open(t, '/', enabled: true, client: claude(status: 401));
    await tap(t, find.byTooltip('Швидке введення'));
    await t.enterText(find.byKey(const Key('ai-phrase')), 'кава 85');
    await tap(t, find.text('Розібрати'));
    expect(find.text('Неправильний API-ключ'), findsOneWidget);
    expect(find.byKey(const Key('ai-phrase')), findsOneWidget);
    await disposeApp(t, db);
  });
}
