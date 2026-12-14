import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/app/version.dart';
import 'package:obr_budget/core/period/period.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/settings_repo.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  /// A fresh app (new ProviderScope and router) over the same [db].
  Future<void> open(WidgetTester t, String location) async {
    await t.pumpWidget(const SizedBox());
    usePhoneSize(t, height: 1400);
    await pumpApp(t, db, location: location, overrides: [today]);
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

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  test('kAppVersion matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':')[1].trim().split('+').first, kAppVersion);
  });

  testWidgets('settings list shows base currency and version', (t) async {
    await open(t, '/settings');
    expect(find.text('Налаштування'), findsOneWidget);
    expect(find.text('Основна валюта'), findsOneWidget);
    expect(find.text('UAH'), findsOneWidget);
    expect(find.text('Курси валют'), findsOneWidget);
    expect(find.text('Імпорт з бекапу'), findsOneWidget);
    expect(find.text('Версія $kAppVersion'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('Sunday as first weekday moves the home week and persists', (t) async {
    await t.runAsync(() => seedAccount(db, 'card', 'UAH'));
    await open(t, '/settings');
    expect(find.text('Понеділок'), findsOneWidget);
    await tap(t, find.text('Перший день тижня'));
    await tap(t, find.text('Неділя'));
    expect(find.text('Неділя'), findsOneWidget);
    expect(await t.runAsync(() => SettingsRepo(db).firstWeekday()), DateTime.sunday);

    await open(t, '/');
    expect(find.text('6 груд. - 12 груд.'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('default period Місяць opens home on the month', (t) async {
    await t.runAsync(() => seedAccount(db, 'card', 'UAH'));
    await open(t, '/settings');
    await tap(t, find.text('Період за замовчуванням'));
    await tap(t, find.text('Місяць'));
    expect(await t.runAsync(() => SettingsRepo(db).defaultPeriod()), PeriodKind.month);

    await open(t, '/');
    expect(find.text('Грудень 2026'), findsOneWidget);
    await disposeApp(t, db);
  });
}
