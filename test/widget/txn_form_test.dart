import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/summary.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() => seedHomeData(db));
    usePhoneSize(t);
    await pumpApp(t, db, location: location, overrides: [today]);
  }

  Future<List<Txn>> newTxns(WidgetTester t) async =>
      (await t.runAsync(() => db.select(db.txns).get()))!.where((x) => x.uid.length > 1).toList();

  Future<void> tapAndSettle(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pump();
    await settleDb(t);
  }

  FilledButton saveButton(WidgetTester t, String label) =>
      t.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  testWidgets('adds an expense', (t) async {
    await open(t, '/tx/new?type=Expense&account=card');
    expect(find.text('Додати транзакції'), findsOneWidget);
    await t.enterText(find.byKey(const Key('amount')), '350');
    await t.pump();
    expect(saveButton(t, 'Додати').onPressed, isNull, reason: 'no category yet');
    await tapAndSettle(t, find.text('Кафе'));
    await tapAndSettle(t, find.widgetWithText(FilledButton, 'Додати'));
    await t.pump(const Duration(seconds: 1));
    final added = await newTxns(t);
    expect(added, hasLength(1));
    expect(added.single.amountInAccountCurrency, 35000);
    expect(added.single.accountUid, 'card');
    expect(added.single.categoryUid, 'cafe');
    expect(added.single.date, '2026-12-07');
    await disposeApp(t, db);
  });

  testWidgets('double tap on Додати saves once', (t) async {
    await open(t, '/tx/new?type=Expense&account=card');
    await t.enterText(find.byKey(const Key('amount')), '10');
    await tapAndSettle(t, find.text('Кафе'));
    await t.tap(find.widgetWithText(FilledButton, 'Додати'));
    await t.tap(find.widgetWithText(FilledButton, 'Додати'), warnIfMissed: false);
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    expect(await newTxns(t), hasLength(1));
    await disposeApp(t, db);
  });

  testWidgets('yesterday chip sets the date', (t) async {
    await open(t, '/tx/new?type=Expense&account=card');
    await t.enterText(find.byKey(const Key('amount')), '10');
    await tapAndSettle(t, find.text('Кафе'));
    await tapAndSettle(t, find.text('вчора'));
    await tapAndSettle(t, find.widgetWithText(FilledButton, 'Додати'));
    expect((await newTxns(t)).single.date, '2026-12-06');
    await disposeApp(t, db);
  });

  testWidgets('double tap on Зберегти in edit mode saves once and leaves once', (t) async {
    await open(t, '/tx/b');
    await settleDb(t);
    await tapAndSettle(t, find.byTooltip('Редагувати'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byKey(const Key('amount')), '500');
    await t.tap(find.widgetWithText(FilledButton, 'Зберегти'));
    await t.tap(find.widgetWithText(FilledButton, 'Зберегти'), warnIfMissed: false);
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
    expect(find.text('Деталі транзакції'), findsOneWidget, reason: 'popped once, back on the details');
    final b = await t.runAsync(() => (db.select(db.txns)..where((x) => x.uid.equals('b'))).getSingle());
    expect(b!.amountInAccountCurrency, 50000);
    expect(await t.runAsync(() => db.select(db.txns).get()), hasLength(5));
    await disposeApp(t, db);
  });

  testWidgets('edit changes the stored amount and the balance', (t) async {
    await open(t, '/tx/b/edit');
    expect(find.text('Редагувати транзакцію'), findsOneWidget);
    expect(find.widgetWithText(TextField, '220'), findsOneWidget);
    await t.enterText(find.byKey(const Key('amount')), '500');
    await tapAndSettle(t, find.widgetWithText(FilledButton, 'Зберегти'));
    final b = await t.runAsync(() => (db.select(db.txns)..where((x) => x.uid.equals('b'))).getSingle());
    expect(b!.amountInAccountCurrency, 50000);
    expect(b.comment, 'обід');
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances['card'], 2500000 - 18000 - 50000 - 120000);
    await disposeApp(t, db);
  });

  testWidgets('missing rate refuses to save and explains', (t) async {
    await open(t, '/tx/new?type=Expense&account=usd');
    await t.enterText(find.byKey(const Key('amount')), '10');
    await tapAndSettle(t, find.text('Кафе'));
    await tapAndSettle(t, find.widgetWithText(FilledButton, 'Додати'));
    expect(find.text('Немає курсу USD → UAH'), findsOneWidget);
    expect(await newTxns(t), isEmpty);
    await disposeApp(t, db);
  });

  testWidgets('calculator fills the amount', (t) async {
    await open(t, '/tx/new?type=Expense&account=card');
    await t.tap(find.byTooltip('Калькулятор'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Калькулятор'), findsOneWidget);
    for (final k in ['1', '0', '0', '+', '5', '0', '×', '2', '=']) {
      await t.tap(find.byKey(Key('calc-$k')));
      await t.pump();
    }
    expect(find.byKey(const Key('calc-result')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('calc-result')), matching: find.text('200')), findsOneWidget);
    await t.tap(find.byTooltip('Готово'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.widgetWithText(TextField, '200'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('default account is the one of the most recent transaction', (t) async {
    await open(t, '/tx/new?type=Expense');
    expect(find.text('Картка'), findsOneWidget); // 'Долари' sorts first but 'b' (07.12) is on 'Картка'
    expect(find.text('Долари'), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('save button stays above the keyboard', (t) async {
    await open(t, '/tx/new?type=Expense&account=card');
    t.view.viewInsets = const FakeViewPadding(bottom: 400);
    addTearDown(t.view.resetViewInsets);
    await t.pump();
    final button = t.getRect(find.widgetWithText(FilledButton, 'Додати'));
    expect(button.bottom, lessThanOrEqualTo(1000 - 400));
    await disposeApp(t, db);
  });

  testWidgets('choosing a category hides the keyboard', (t) async {
    await open(t, '/tx/new?type=Expense&account=card');
    await t.tap(find.byKey(const Key('amount')));
    await t.pump();
    expect(t.testTextInput.isVisible, isTrue);
    await t.tap(find.text('Кафе'));
    await t.pump();
    expect(t.testTextInput.isVisible, isFalse);
    await disposeApp(t, db);
  });

  testWidgets('never saves to an account that is not shown', (t) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await seedAccount(db, 'usd', 'USD', title: 'Долари');
      await seedAccount(db, 'card', 'UAH', title: 'Картка');
      await seedAccount(db, 'old', 'UAH', title: 'Закрита', archived: true);
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      await seedTxn(db, 'z', 'Expense', 'old', 'cafe', '2026-12-07', 100);
      await seedRate(db, 'USD', 'UAH', 44.5);
    });
    usePhoneSize(t);
    await pumpApp(t, db, location: '/tx/new?type=Expense', overrides: [today]);
    expect(find.text('Закрита'), findsNothing);
    final shown = find.text('Долари').evaluate().isNotEmpty ? 'usd' : 'card';
    await t.enterText(find.byKey(const Key('amount')), '5');
    await t.tap(find.text('Кафе'));
    await t.pump();
    await settleDb(t);
    await t.tap(find.widgetWithText(FilledButton, 'Додати'));
    await t.pump();
    await settleDb(t);
    final added = (await t.runAsync(() => db.select(db.txns).get()))!.where((x) => x.uid != 'z').single;
    expect(added.accountUid, shown);
    await disposeApp(t, db);
  });
}
