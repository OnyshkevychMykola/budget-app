import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/core/schedule/schedule.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/reminders_repo.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location, {Future<void> Function()? seed}) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await seedAccount(db, 'card', 'UAH', title: 'Картка');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      if (seed != null) await seed();
    });
    usePhoneSize(t, height: 1400);
    await pumpApp(t, db, location: location, overrides: [today]);
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pump();
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  Future<List<Reminder>> reminders(WidgetTester t) async => (await t.runAsync(() => db.select(db.reminders).get()))!;

  ReminderDraft rent({bool auto = false}) => ReminderDraft(
        kind: 'regularPayment',
        title: 'Оренда',
        type: 'Expense',
        frequency: Frequency.month,
        startDate: '2026-12-15',
        time: '20:00',
        addAutomatically: auto,
        accountUid: 'card',
        categoryUid: 'cafe',
        amount: 30000,
        currencyCode: 'UAH',
      );

  testWidgets('empty state', (t) async {
    await open(t, '/reminders');
    expect(find.text('Регулярні платежі'), findsOneWidget);
    expect(find.text('Додайте регулярний платіж'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('title is required', (t) async {
    await open(t, '/reminders/new');
    expect(find.text('Створити нагадування'), findsOneWidget);
    await t.enterText(find.byKey(const Key('amount')), '300');
    await tap(t, find.widgetWithText(FilledButton, 'Створити'));
    expect(find.text("Обов'язкове поле"), findsOneWidget);
    expect(await reminders(t), isEmpty);
    await disposeApp(t, db);
  });

  testWidgets('monthly auto payment from today books now and lists the next date', (t) async {
    await open(t, '/reminders');
    await tap(t, find.byType(FloatingActionButton));
    await t.enterText(find.byKey(const Key('title')), 'Оренда');
    await t.enterText(find.byKey(const Key('amount')), '300');
    await tap(t, find.byKey(const Key('frequency')));
    await tap(t, find.text('Щомісяця').last);
    await tap(t, find.byKey(const Key('auto')));
    await tap(t, find.text('Виберіть категорію'));
    await tap(t, find.text('Кафе').last);
    await tap(t, find.widgetWithText(FilledButton, 'Створити'));

    final r = (await reminders(t)).single;
    expect(r.kind, 'regularPayment');
    expect(r.period, 'Month');
    expect(r.startDate, '2026-12-07');
    expect(r.time, '20:00');
    expect(r.addAutomatically, isTrue);
    expect(r.amount, 30000);
    expect(r.categoryUid, 'cafe');
    final txns = (await t.runAsync(() => db.select(db.txns).get()))!;
    expect(txns.single.date, '2026-12-07');
    expect(txns.single.amountInAccountCurrency, 30000);
    expect(txns.single.comment, 'Оренда');

    expect(find.text('Регулярні платежі'), findsOneWidget);
    expect(find.text('Оренда'), findsOneWidget);
    expect(find.text('наступний: 07.01.2027'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('turning auto on for a past start does not book the past', (t) async {
    late String uid;
    await open(t, '/reminders', seed: () async => uid = await RemindersRepo(db).create(ReminderDraft(
        kind: 'regularPayment', title: 'Оренда', type: 'Expense', frequency: Frequency.month,
        startDate: '2026-10-07', time: '20:00', addAutomatically: false,
        accountUid: 'card', categoryUid: 'cafe', amount: 30000, currencyCode: 'UAH')));
    await tap(t, find.text('Оренда'));
    await tap(t, find.byKey(const Key('auto')));
    await tap(t, find.widgetWithText(FilledButton, 'Зберегти'));
    final txns = (await t.runAsync(() => db.select(db.txns).get()))!;
    expect(txns.map((x) => x.date), ['2026-12-07'], reason: 'only today, not Oct/Nov');
    expect((await reminders(t)).single.uid, uid);
    await disposeApp(t, db);
  });

  testWidgets('switch off persists enabled=false', (t) async {
    await open(t, '/reminders', seed: () => RemindersRepo(db).create(rent()));
    expect(find.text('наступний: 15.12.2026'), findsOneWidget);
    await tap(t, find.byType(Switch));
    expect((await reminders(t)).single.enabled, isFalse);
    await disposeApp(t, db);
  });

  testWidgets('edit saves and delete asks before removing', (t) async {
    late String uid;
    await open(t, '/reminders', seed: () async => uid = await RemindersRepo(db).create(rent()));
    await tap(t, find.text('Оренда'));
    expect(find.text('Редагувати нагадування'), findsOneWidget);
    expect(find.text('15.12.2026'), findsOneWidget);
    await t.enterText(find.byKey(const Key('title')), 'Квартира');
    await tap(t, find.widgetWithText(FilledButton, 'Зберегти'));
    expect((await reminders(t)).single.title, 'Квартира');
    expect((await reminders(t)).single.uid, uid);

    await tap(t, find.text('Квартира'));
    await tap(t, find.text('ВИДАЛИТИ'));
    expect(find.text('Видалити регулярний платіж?'), findsOneWidget);
    await tap(t, find.text('НІ'));
    expect((await reminders(t)).single.isRemoved, isFalse);
    await tap(t, find.text('ВИДАЛИТИ'));
    await tap(t, find.text('ТАК'));
    expect((await reminders(t)).single.isRemoved, isTrue);
    expect(find.text('Додайте регулярний платіж'), findsOneWidget);
    await disposeApp(t, db);
  });
}
