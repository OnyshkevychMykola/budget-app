import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/summary.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

const nb = '\u00A0';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location, {bool seed = true}) async {
    db = AppDatabase(NativeDatabase.memory());
    if (seed) {
      await t.runAsync(() async {
        await seedAccount(db, 'card', 'UAH', title: 'Картка');
        await seedAccount(db, 'empty', 'UAH', title: 'Порожній');
        await seedTxn(db, 'x', 'Income', 'card', null, '2026-12-01', 100000);
      });
    }
    usePhoneSize(t, height: 1200);
    await pumpApp(t, db, location: location, overrides: [today]);
    await t.pump(const Duration(seconds: 1)); // FAB entrance
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pump();
    await settleDb(t);
    await t.pump(const Duration(seconds: 1)); // page transitions
    await settleDb(t);
  }

  Future<Account?> byTitle(WidgetTester t, String title) async =>
      (await t.runAsync(() => db.select(db.accounts).get()))!.where((a) => a.title == title).firstOrNull;

  testWidgets('creates an account with an opening balance', (t) async {
    await open(t, '/accounts/new', seed: false);
    expect(find.text('Додати рахунок'), findsOneWidget);
    await t.enterText(find.byKey(const Key('opening')), '5000');
    await t.enterText(find.byKey(const Key('title')), 'Картка');
    await tap(t, find.byKey(const Key('icon-creditCard')));
    await tap(t, find.byKey(const Key('color-2')));
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    final a = await byTitle(t, 'Картка');
    expect(a, isNotNull);
    expect(a!.icon, 'creditCard');
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances[a.uid], 500000);
    expect(find.text('Рахунки'), findsOneWidget);
    expect(find.text('5${nb}000$nb₴'), findsNWidgets(2));
    await disposeApp(t, db);
  });

  testWidgets('title and colour are required', (t) async {
    await open(t, '/accounts/new', seed: false);
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    expect(find.text('Введіть назву рахунку'), findsOneWidget);
    expect(find.text('Виберіть колір рахунку'), findsOneWidget);
    expect(await t.runAsync(() => db.select(db.accounts).get()), isEmpty);
    await disposeApp(t, db);
  });

  testWidgets('row opens edit; renaming shows in the list', (t) async {
    await open(t, '/accounts');
    await tap(t, find.text('Картка'));
    expect(find.text('Редагувати рахунок'), findsOneWidget);
    await t.enterText(find.byKey(const Key('title')), 'Моно');
    await tap(t, find.widgetWithText(FilledButton, 'Зберегти'));
    expect(find.text('Моно'), findsOneWidget);
    expect(find.text('Картка'), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('archive hides from list and total, archive section brings it back', (t) async {
    await open(t, '/accounts');
    await tap(t, find.text('Картка'));
    await tap(t, find.text('В АРХІВ'));
    expect(find.text('Рахунки'), findsOneWidget);
    expect(find.text('Картка'), findsNothing);
    expect(find.text('0$nb₴'), findsNWidgets(2)); // total + «Порожній»
    await tap(t, find.text('Архів (1)'));
    await tap(t, find.text('Картка'));
    await tap(t, find.text('З АРХІВУ'));
    expect(find.text('Картка'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('delete needs a zero balance', (t) async {
    await open(t, '/accounts/card/edit');
    await tap(t, find.text('ВИДАЛИТИ'));
    expect(find.text('Спочатку обнуліть баланс рахунку'), findsOneWidget);
    expect((await byTitle(t, 'Картка'))!.isRemoved, isFalse);
    await disposeApp(t, db);
  });

  testWidgets('delete of an empty account asks and removes', (t) async {
    await open(t, '/accounts/empty/edit');
    await tap(t, find.text('ВИДАЛИТИ'));
    expect(find.text('Видалити рахунок?'), findsOneWidget);
    await tap(t, find.text('ТАК'));
    expect((await byTitle(t, 'Порожній'))!.isRemoved, isTrue);
    await disposeApp(t, db);
  });

  testWidgets('accounts screen has transfer buttons and add button', (t) async {
    await open(t, '/accounts');
    expect(find.text('Історія переказів'), findsOneWidget);
    expect(find.text('Новий переказ'), findsOneWidget);
    await tap(t, find.byTooltip('Додати рахунок'));
    expect(find.text('Додати рахунок'), findsWidgets);
    await disposeApp(t, db);
  });

  testWidgets('save button stays above the keyboard', (t) async {
    await open(t, '/accounts/new', seed: false);
    t.view.viewInsets = const FakeViewPadding(bottom: 500);
    addTearDown(t.view.resetViewInsets);
    await t.pump();
    expect(t.getRect(find.widgetWithText(FilledButton, 'Додати')).bottom, lessThanOrEqualTo(1200 - 500));
    await disposeApp(t, db);
  });
}
