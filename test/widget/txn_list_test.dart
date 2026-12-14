import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

const nb = '\u00A0';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() => seedHomeData(db));
    usePhoneSize(t);
    await pumpApp(t, db, location: location, overrides: [today]);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await settleDb(t);
  }

  double y(WidgetTester t, String text) => t.getTopLeft(find.text(text)).dy;

  testWidgets('month list grouped by day, newest first, with total', (t) async {
    await open(t, '/transactions');
    expect(find.text('Транзакції'), findsOneWidget);
    await tap(t, find.text('Місяць'));
    expect(find.text('Загалом: 1${nb}600$nb₴'), findsOneWidget);
    expect(y(t, '7 грудня 2026 р. (пн)'), lessThan(y(t, '6 грудня 2026 р. (нд)')));
    expect(y(t, '6 грудня 2026 р. (нд)'), lessThan(y(t, '5 грудня 2026 р. (сб)')));
    expect(find.text('Картка'), findsNWidgets(3));
    await disposeApp(t, db);
  });

  testWidgets('sort by amount is one flat list, biggest first', (t) async {
    await open(t, '/transactions');
    await tap(t, find.text('Місяць'));
    await tap(t, find.byTooltip('Сортування'));
    await tap(t, find.text('За сумою'));
    expect(find.text('7 грудня 2026 р. (пн)'), findsNothing);
    expect(y(t, '1${nb}200$nb₴'), lessThan(y(t, '220$nb₴')));
    expect(y(t, '220$nb₴'), lessThan(y(t, '180$nb₴')));
    await disposeApp(t, db);
  });

  testWidgets('search by comment', (t) async {
    await open(t, '/transactions');
    await tap(t, find.text('Місяць'));
    await tap(t, find.byTooltip('Пошук'));
    await t.enterText(find.byKey(const Key('search')), 'ОБІД');
    await t.pump();
    await settleDb(t);
    expect(find.text('220$nb₴'), findsOneWidget);
    expect(find.text('180$nb₴'), findsNothing);
    expect(find.text('Загалом: 220$nb₴'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('category filter', (t) async {
    await open(t, '/transactions');
    await tap(t, find.text('Місяць'));
    await tap(t, find.byTooltip('Фільтр'));
    expect(find.text('Фільтри'), findsOneWidget);
    await tap(t, find.text('Дім').last);
    await tap(t, find.text('ЗАСТОСУВАТИ'));
    expect(find.text('Загалом: 1${nb}200$nb₴'), findsOneWidget);
    expect(find.text('220$nb₴'), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('switching type clears the category filter', (t) async {
    await open(t, '/transactions');
    await tap(t, find.text('Місяць'));
    await tap(t, find.byTooltip('Фільтр'));
    await tap(t, find.text('Дім').last);
    await tap(t, find.text('ЗАСТОСУВАТИ'));
    expect(find.text('220$nb₴'), findsNothing);
    await tap(t, find.text('ДОХІД'));
    expect(find.text('Загалом: 25${nb}000$nb₴'), findsOneWidget);
    await tap(t, find.text('ВИТРАТИ'));
    expect(find.text('220$nb₴'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('empty period message', (t) async {
    await open(t, '/transactions');
    await tap(t, find.text('ДОХІД'));
    expect(find.text('За вибраний період не було транзакцій'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('category screen shows its title, sum and rows', (t) async {
    await open(t, '/category/cafe?type=Expense&from=2026-12-01&to=2026-12-31');
    expect(find.text('КАФЕ'), findsOneWidget);
    expect(find.text('400$nb₴'), findsOneWidget);
    expect(find.text('220$nb₴'), findsOneWidget);
    expect(find.text('180$nb₴'), findsOneWidget);
    expect(find.text('1${nb}200$nb₴'), findsNothing);
    await disposeApp(t, db);
  });
}
