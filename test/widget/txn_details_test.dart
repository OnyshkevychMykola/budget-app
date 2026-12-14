import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('shows the transaction', (t) async {
    await open(t, '/tx/b');
    expect(find.text('Деталі транзакції'), findsOneWidget);
    expect(find.text('220$nb₴'), findsOneWidget);
    expect(find.text('Картка'), findsOneWidget);
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('7 грудня 2026 р. (пн)'), findsOneWidget);
    expect(find.text('обід'), findsOneWidget);
    expect(find.textContaining('Створено 01.12.2026 о '), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('foreign amount shown next to the account amount', (t) async {
    await open(t, '/tx/e');
    expect(find.text('10$nb\$'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('delete asks, removes and restores the balance', (t) async {
    await open(t, '/tx/b');
    await tap(t, find.text('ВИДАЛИТИ'));
    expect(find.text('Видалити транзакцію?'), findsOneWidget);
    await tap(t, find.text('ТАК'));
    final b = await t.runAsync(() => (db.select(db.txns)..where((x) => x.uid.equals('b'))).getSingle());
    expect(b!.isRemoved, isTrue);
    final s = await t.runAsync(() => computeSummary(db));
    expect(s!.allBalances['card'], 2500000 - 18000 - 120000);
    await disposeApp(t, db);
  });

  testWidgets('copy creates the same transaction dated today', (t) async {
    await open(t, '/tx/a');
    await tap(t, find.text('КОПІЮВАТИ'));
    final rows = await t.runAsync(() => db.select(db.txns).get());
    final copy = rows!.where((x) => x.uid.length > 1).single;
    expect(copy.amountInAccountCurrency, 18000);
    expect(copy.date, '2026-12-07');
    expect(find.text('7 грудня 2026 р. (пн)'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('double tap on КОПІЮВАТИ makes one copy', (t) async {
    await open(t, '/tx/a');
    await t.tap(find.text('КОПІЮВАТИ'));
    await t.tap(find.text('КОПІЮВАТИ'), warnIfMissed: false);
    await t.pump();
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    final rows = await t.runAsync(() => db.select(db.txns).get());
    expect(rows!.where((x) => x.uid.length > 1), hasLength(1));
    await disposeApp(t, db);
  });
}
