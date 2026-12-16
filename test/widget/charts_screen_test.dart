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

  Future<void> open(WidgetTester t, {Future<void> Function(AppDatabase)? seed}) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() => (seed ?? seedHomeData)(db));
    usePhoneSize(t);
    await pumpApp(t, db, location: '/charts', overrides: [today]);
  }

  Future<void> tapText(WidgetTester t, String text) async {
    await t.tap(find.text(text));
    await t.pump();
    await settleDb(t);
  }

  testWidgets('ЗАГАЛЬНІ by months shows income, expense and profit', (t) async {
    final sem = t.ensureSemantics();
    await open(t);
    expect(find.text('2026'), findsOneWidget);
    expect(find.bySemanticsLabel('гру: дохід 25\u00A0000\u00A0₴, витрати 1\u00A0600\u00A0₴, прибуток 23\u00A0400\u00A0₴'),
        findsOneWidget);
    // a USD-account expense counts in base currency (44 500 minor UAH)
    expect(find.bySemanticsLabel('лис: витрати 445\u00A0₴, втрати 445\u00A0₴'), findsOneWidget);
    expect(find.text('дохід'), findsOneWidget); // legend
    await t.tap(find.text('гру'));
    await t.pump();
    expect(find.byKey(const Key('chart-tooltip')), findsOneWidget);
    sem.dispose();
    await disposeApp(t, db);
  });

  testWidgets('ВИТРАТИ by date shows one stacked bar for the 7th', (t) async {
    final sem = t.ensureSemantics();
    await open(t);
    await tapText(t, 'ВИТРАТИ');
    await tapText(t, 'за датою');
    expect(find.text('7 груд. - 13 груд.'), findsOneWidget);
    expect(find.bySemanticsLabel('7: 220\u00A0₴'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^\d+: ')), findsOneWidget);
    sem.dispose();
    await disposeApp(t, db);
  });

  testWidgets('previous year has no data', (t) async {
    await open(t);
    await t.tap(find.byIcon(Icons.chevron_left));
    await t.pump();
    await settleDb(t);
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('Немає даних за цей період'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('drawer opens the screen', (t) async {
    await open(t);
    await t.tap(find.byIcon(Icons.menu));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.descendant(of: find.byType(Drawer), matching: find.text('Діаграми')), findsOneWidget);
    await disposeApp(t, db);
  });

  Future<void> back(WidgetTester t, int times) async {
    for (var i = 0; i < times; i++) {
      await t.tap(find.byIcon(Icons.chevron_left));
      await t.pump();
      await settleDb(t);
    }
  }

  Future<void> pickAccount(WidgetTester t, String title) async {
    await t.tap(find.text('Загалом'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text(title));
    await t.pump();
    await t.tap(find.text('ВИБРАТИ'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  testWidgets('years grouping with a single transaction', (t) async {
    final sem = t.ensureSemantics();
    await open(t, seed: (d) async {
      await seedAccount(d, 'card', 'UAH');
      await seedTxn(d, 'x', 'Expense', 'card', null, '2026-12-06', 10000);
    });
    await tapText(t, 'за роками');
    expect(find.text('Усі роки'), findsOneWidget);
    expect(find.bySemanticsLabel('2026: витрати 100\u00A0₴, втрати 100\u00A0₴'), findsOneWidget);
    expect(t.takeException(), isNull);
    sem.dispose();
    await disposeApp(t, db);
  });

  testWidgets('weeks of an empty month and days of an empty week show no data', (t) async {
    await open(t);
    await tapText(t, 'по тижнях');
    await back(t, 2); // October 2026
    expect(find.text('Немає даних за цей період'), findsOneWidget);
    await tapText(t, 'за датою');
    await back(t, 2); // 23-29 November
    expect(find.text('Немає даних за цей період'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('an account without transactions shows no data', (t) async {
    await open(t, seed: (d) async {
      await seedHomeData(d);
      await seedAccount(d, 'empty', 'UAH', title: 'Порожній');
    });
    await pickAccount(t, 'Порожній');
    expect(find.text('Немає даних за цей період'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('USD account chosen in the picker is charted in base currency', (t) async {
    final sem = t.ensureSemantics();
    await open(t);
    await pickAccount(t, 'Долари');
    expect(find.bySemanticsLabel('лис: витрати 445\u00A0₴, втрати 445\u00A0₴'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^гру: ')), findsNothing);
    sem.dispose();
    await disposeApp(t, db);
  });

  testWidgets('four type tabs keep a gap between labels on a phone', (t) async {
    await open(t);
    usePhoneSize(t, width: 393);
    await t.pump();
    final all = t.getRect(find.text('ЗАГАЛЬНІ')), exp = t.getRect(find.text('ВИТРАТИ'));
    expect(all.left, greaterThanOrEqualTo(6));
    expect(exp.left - all.right, greaterThanOrEqualTo(10));
    await disposeApp(t, db);
  });

  group('БАЛАНС', () {
    const nb = '\u00A0';
    Future<void> withRate(AppDatabase d) async {
      await seedHomeData(d);
      await seedRate(d, 'USD', 'UAH', 44.5);
    }

    testWidgets('months: end-of-month totals at today\'s rate, only months/years groupings', (t) async {
      await open(t, seed: withRate);
      await tapText(t, 'по тижнях');
      await tapText(t, 'БАЛАНС');
      expect(find.text('по тижнях'), findsNothing);
      expect(find.text('за датою'), findsNothing);
      expect(find.text('за роками'), findsOneWidget);
      expect(find.bySemanticsLabel('гру: 07.12.2026: 22${nb}955$nb₴'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^лис: 30\.11\.2026: .*445')), findsOneWidget);
      expect(find.textContaining('без курсу'), findsNothing);
      await tapText(t, 'за роками');
      expect(find.bySemanticsLabel('2026: 07.12.2026: 22${nb}955$nb₴'), findsOneWidget);
      await disposeApp(t, db);
    });

    testWidgets('archived accounts are counted', (t) async {
      await open(t, seed: (d) async {
        await withRate(d);
        await seedAccount(d, 'old', 'UAH', title: 'Старий', archived: true);
        await seedTxn(d, 'o', 'Income', 'old', 'sal', '2026-12-02', 100000);
      });
      await tapText(t, 'БАЛАНС');
      expect(find.bySemanticsLabel('гру: 07.12.2026: 23${nb}955$nb₴'), findsOneWidget);
      await disposeApp(t, db);
    });

    testWidgets('a currency without a rate is left out with a note', (t) async {
      await open(t);
      await tapText(t, 'БАЛАНС');
      expect(find.bySemanticsLabel('гру: 07.12.2026: 23${nb}400$nb₴'), findsOneWidget);
      expect(find.text('без курсу: \$'), findsOneWidget);
      await disposeApp(t, db);
    });

    testWidgets('years start at the first opening balance, not the first transaction', (t) async {
      await open(t, seed: (d) async {
        await withRate(d);
        await seedTransfer(d, 'open', null, 'card', 50000, 'UAH', 50000, 'UAH', '2024-03-01');
      });
      await tapText(t, 'БАЛАНС');
      await tapText(t, 'за роками');
      expect(find.bySemanticsLabel('2024: 31.12.2024: 500$nb₴'), findsOneWidget);
      await disposeApp(t, db);
    });

    testWidgets('no half-loaded totals while transfers and rates load', (t) async {
      await open(t, seed: withRate);
      await t.tap(find.text('БАЛАНС'));
      await t.pump();
      expect(find.textContaining('без курсу'), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^гру: ')), findsNothing);
      await settleDb(t);
      expect(find.bySemanticsLabel('гру: 07.12.2026: 22${nb}955$nb₴'), findsOneWidget);
      await disposeApp(t, db);
    });

    testWidgets('one account through the picker', (t) async {
      await open(t, seed: withRate);
      await tapText(t, 'БАЛАНС');
      await pickAccount(t, 'Долари');
      expect(find.bySemanticsLabel(RegExp(r'^гру: 07\.12\.2026: .*445')), findsOneWidget);
      await disposeApp(t, db);
    });
  });
}
