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

  Future<void> open(WidgetTester t, String location,
      {bool oneAccount = false, Future<void> Function()? extra}) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await seedAccount(db, 'main', 'UAH', title: 'Головний');
      if (!oneAccount) {
        await seedAccount(db, 'card', 'UAH', title: 'Картка');
        await seedAccount(db, 'usd', 'USD', title: 'Долари');
        await seedRate(db, 'USD', 'UAH', 44.5);
      }
      await extra?.call();
    });
    usePhoneSize(t, height: 1200);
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

  Future<void> choose(WidgetTester t, String field, String account) async {
    await tap(t, find.text(field));
    await tap(t, find.descendant(of: find.byType(SimpleDialog), matching: find.text(account)));
  }

  testWidgets('transfer between two UAH accounts moves both balances', (t) async {
    await open(t, '/transfers/new');
    expect(find.text('Створити переказ'), findsOneWidget);
    await choose(t, 'Переказ з рахунку', 'Головний');
    await choose(t, 'Перевести на рахунок', 'Картка');
    await t.enterText(find.byKey(const Key('fromAmount')), '2000');
    await t.pump();
    expect(find.byKey(const Key('toAmount')), findsNothing);
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances['main'], -200000);
    expect(s.allBalances['card'], 200000);
    await disposeApp(t, db);
  });

  testWidgets('different currencies prefill the received amount', (t) async {
    await open(t, '/transfers/new');
    await choose(t, 'Переказ з рахунку', 'Головний');
    await choose(t, 'Перевести на рахунок', 'Долари');
    await t.enterText(find.byKey(const Key('fromAmount')), '4450');
    await t.pump();
    expect(find.text('Сума зарахування'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('toAmount')), matching: find.text('100')), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances['usd'], 10000);
    await disposeApp(t, db);
  });

  testWidgets('received amount uses rates of the base currency setting', (t) async {
    await open(t, '/transfers/new', oneAccount: true, extra: () async {
      await seedAccount(db, 'usd', 'USD', title: 'Долари');
      await db.into(db.settings).insert(SettingsCompanion.insert(key: 'defaultCurrency', value: 'EUR'));
      await seedRate(db, 'UAH', 'EUR', 0.02);
      await seedRate(db, 'USD', 'EUR', 0.8);
    });
    await choose(t, 'Переказ з рахунку', 'Головний');
    await choose(t, 'Перевести на рахунок', 'Долари');
    await t.enterText(find.byKey(const Key('fromAmount')), '4000');
    await t.pump();
    expect(find.descendant(of: find.byKey(const Key('toAmount')), matching: find.text('100')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('same account is rejected with a message', (t) async {
    await open(t, '/transfers/new');
    await choose(t, 'Переказ з рахунку', 'Головний');
    await choose(t, 'Перевести на рахунок', 'Головний');
    await t.enterText(find.byKey(const Key('fromAmount')), '10');
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    expect(find.text('Виберіть різні рахунки'), findsOneWidget);
    expect(await t.runAsync(() => db.select(db.transfers).get()), isEmpty);
    await disposeApp(t, db);
  });

  testWidgets('needs two active accounts', (t) async {
    await open(t, '/transfers/new', oneAccount: true);
    expect(find.text('Для створення переказу потрібно щонайменше два активні рахунки.'), findsOneWidget);
    expect(find.text('Закрити'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('history lists transfers and opening balances', (t) async {
    await open(t, '/transfers', extra: () async {
      await seedTransfer(db, 'tr1', 'main', 'card', 200000, 'UAH', 200000, 'UAH', '2026-12-07');
      await seedTransfer(db, 'op1', null, 'card', 500000, 'UAH', 500000, 'UAH', '2026-12-07');
      await seedTransfer(db, 'tr2', 'main', 'usd', 450000, 'UAH', 10000, 'USD', '2026-12-07');
    });
    expect(find.text('Перекази'), findsOneWidget);
    expect(find.text('7 грудня 2026 р. (пн)'), findsOneWidget);
    expect(find.text('2${nb}000$nb₴'), findsOneWidget);
    expect(find.text('Початковий баланс'), findsOneWidget);
    expect(find.text('+${nb}5${nb}000$nb₴'), findsOneWidget);
    expect(find.text('100$nb\$ ← 4${nb}500$nb₴'), findsOneWidget);
    await tap(t, find.text('2${nb}000$nb₴'));
    expect(find.text('Редагувати переказ'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('fromAmount')), matching: find.text('2000')), findsOneWidget);
    await disposeApp(t, db);
  });

  Future<void> seedTr1() async {
    await seedTransfer(db, 'tr1', 'main', 'card', 200000, 'UAH', 200000, 'UAH', '2026-12-07');
    await seedTransfer(db, 'op1', null, 'card', 500000, 'UAH', 500000, 'UAH', '2026-12-07');
  }

  testWidgets('delete from the edit screen returns the money', (t) async {
    await open(t, '/transfers/tr1/edit', extra: seedTr1);
    await tap(t, find.text('ВИДАЛИТИ'));
    expect(find.text('Видалити переказ?'), findsOneWidget);
    await tap(t, find.text('ТАК'));
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances['main'], 0);
    expect(s.allBalances['card'], 500000);
    final tr = await t.runAsync(() => (db.select(db.transfers)..where((x) => x.uid.equals('tr1'))).getSingle());
    expect(tr!.isRemoved, isTrue);
    await disposeApp(t, db);
  });

  testWidgets('long press in history deletes after confirmation', (t) async {
    await open(t, '/transfers', extra: seedTr1);
    await t.longPress(find.text('2${nb}000$nb₴'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Видалити переказ?'), findsOneWidget);
    await tap(t, find.text('НІ'));
    expect(find.text('2${nb}000$nb₴'), findsOneWidget);
    await t.longPress(find.text('2${nb}000$nb₴'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await tap(t, find.text('ТАК'));
    expect(find.text('2${nb}000$nb₴'), findsNothing);
    expect(find.text('Початковий баланс'), findsOneWidget);
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances['main'], 0);
    await disposeApp(t, db);
  });

  testWidgets('opening balance rows cannot be deleted', (t) async {
    await open(t, '/transfers', extra: seedTr1);
    await t.longPress(find.text('Початковий баланс'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Видалити переказ?'), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('changing to an account in another currency re-derives the received amount', (t) async {
    await open(t, '/transfers/tr1/edit', extra: seedTr1);
    await choose(t, 'Перевести на рахунок', 'Долари');
    expect(find.descendant(of: find.byKey(const Key('toAmount')), matching: find.text('44,94')), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Зберегти'));
    final tr = await t.runAsync(() => (db.select(db.transfers)..where((x) => x.uid.equals('tr1'))).getSingle());
    expect(tr!.toCurrencyCode, 'USD');
    expect(tr.toAmount, 4494);
    await disposeApp(t, db);
  });
}
