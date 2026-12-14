import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, {bool seed = true}) async {
    db = AppDatabase(NativeDatabase.memory());
    if (seed) await t.runAsync(() => seedHomeData(db));
    usePhoneSize(t);
    await pumpApp(t, db, overrides: [today]);
  }

  Future<void> tapText(WidgetTester t, String text) async {
    await t.tap(find.text(text));
    await t.pump();
    await settleDb(t);
  }

  testWidgets('shows balance, this week and the category rows', (t) async {
    await open(t);
    expect(find.text('Загалом'), findsOneWidget);
    expect(find.text('23\u00A0400\u00A0₴'), findsOneWidget);
    expect(find.text('ВИТРАТИ'), findsOneWidget);
    expect(find.text('7 груд. - 13 груд.'), findsOneWidget);
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing); // current period
    await disposeApp(t, db);
  });

  testWidgets('month, income and previous periods', (t) async {
    await open(t);
    await tapText(t, 'Місяць');
    expect(find.text('Грудень 2026'), findsOneWidget);
    expect(find.text('Дім'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    await tapText(t, 'ДОХІД');
    expect(find.text('Зарплата'), findsOneWidget);
    await tapText(t, 'ВИТРАТИ');
    await tapText(t, 'Тиждень');
    await t.tap(find.byIcon(Icons.chevron_left));
    await t.pump();
    await settleDb(t);
    await t.tap(find.byIcon(Icons.chevron_left));
    await t.pump();
    await settleDb(t);
    expect(find.text('23 лист. - 29 лист.'), findsOneWidget);
    expect(find.text('Почніть додавати транзакції, щоб переглянути статистику'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('account selector narrows the data', (t) async {
    await open(t);
    await tapText(t, 'Місяць');
    await t.tap(find.text('Загалом'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Виберіть рахунок'), findsOneWidget);
    await t.tap(find.text('Долари'));
    await tapText(t, 'ВИБРАТИ');
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Долари'), findsOneWidget);
    expect(find.text('Почніть додавати транзакції, щоб переглянути статистику'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('category row opens the category screen', (t) async {
    await open(t);
    await tapText(t, 'Кафе');
    await t.pump(const Duration(seconds: 1));
    expect(find.text('КАФЕ'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('empty database shows the start card', (t) async {
    await open(t, seed: false);
    expect(find.text('Ще немає рахунків'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('a long category title stays on one line', (t) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await seedAccount(db, 'card', 'UAH');
      await seedCategory(db, 'long', 'Expense', title: 'Продукти харчування і побут');
      await seedTxn(db, 'x', 'Expense', 'card', 'long', '2026-12-07', 1415118);
    });
    usePhoneSize(t);
    await pumpApp(t, db, overrides: [today]);
    final title = find.text('Продукти харчування і побут');
    expect(t.getRect(title).height, lessThan(2 * 18)); // one line of the 18 sp title, not two
    await disposeApp(t, db);
  });
}
