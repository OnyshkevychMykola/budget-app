import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/main.dart';
import 'package:obr_budget/providers.dart';

import '../support/settle.dart';

const t0 = '2026-12-07T10:00:00.000Z';

Future<void> pumpApp(WidgetTester t, AppDatabase db) async {
  await t.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const ObrBudgetApp(),
  ));
  await settleDb(t);
}

Future<void> disposeApp(WidgetTester t, AppDatabase db) => disposeDb(t, db.close);

void main() {
  testWidgets('shows accounts with balances and the total', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await db.into(db.accounts).insert(AccountsCompanion.insert(
          uid: 'a1', created: t0, modified: t0, title: 'Головний', icon: 'money', color: 0xFF9BB38C, currencyCode: 'UAH'));
      await db.into(db.txns).insert(TxnsCompanion.insert(
          uid: 't1',
          created: t0,
          modified: t0,
          type: 'Income',
          accountUid: 'a1',
          date: '2026-12-07',
          amountInAccountCurrency: 2188500,
          accountCurrencyCode: 'UAH',
          amountInDefaultCurrency: 2188500));
    });
    await pumpApp(t, db);

    expect(find.text('Рахунки'), findsOneWidget);
    expect(find.text('Головний'), findsOneWidget);
    expect(find.text('21 885 ₴'), findsNWidgets(2));
    await disposeApp(t, db);
  });

  testWidgets('a currency without a rate is shown next to the total', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() async {
      await db.into(db.accounts).insert(AccountsCompanion.insert(
          uid: 'e1', created: t0, modified: t0, title: 'Ефір', icon: 'currencyEth', color: 0xFF9BB38C, currencyCode: 'ct:ETH'));
      await db.into(db.transfers).insert(TransfersCompanion.insert(
          uid: 'o1', created: t0, modified: t0, toAccountUid: 'e1', fromAmount: 5, fromCurrencyCode: 'ct:ETH',
          toAmount: 5, toCurrencyCode: 'ct:ETH', date: '2026-12-01'));
    });
    await pumpApp(t, db);
    expect(find.text('без курсу: ETH'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('empty database offers import and fresh start', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(t, db);
    expect(find.text('Ще немає рахунків'), findsOneWidget);
    expect(find.text('Імпортувати з бекапу'), findsOneWidget);
    expect(find.text('Почати з нуля'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('double tap on fresh start creates one account', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(t, db);
    await t.tap(find.text('Почати з нуля'));
    await t.tap(find.text('Почати з нуля'), warnIfMissed: false);
    await settleDb(t);
    expect(find.text('Головний'), findsOneWidget);
    expect(await t.runAsync(() => db.select(db.accounts).get()), hasLength(1));
    expect(await t.runAsync(() => db.select(db.categories).get()), hasLength(15));
    await disposeApp(t, db);
  });

  testWidgets('fresh start creates the main UAH account', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(t, db);
    await t.tap(find.text('Почати з нуля'));
    await settleDb(t);
    expect(find.text('Головний'), findsOneWidget);
    expect(find.text('0 ₴'), findsNWidgets(2));
    await disposeApp(t, db);
  });
}
