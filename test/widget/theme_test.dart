import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/app/theme.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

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

  ThemeMode mode(WidgetTester t) => t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
  Color background(WidgetTester t) => Theme.of(t.element(find.byType(Scaffold).first)).scaffoldBackgroundColor;

  testWidgets('Темна switches the app live and persists', (t) async {
    await t.runAsync(() => seedAccount(db, 'card', 'UAH'));
    await open(t, '/settings');
    expect(mode(t), ThemeMode.system);
    expect(find.text('Системна'), findsOneWidget);
    await tap(t, find.text('Тема'));
    await tap(t, find.text('Темна'));
    expect(mode(t), ThemeMode.dark);
    // Test view platform brightness is light, so dark mode proves the palette switch.
    expect(background(t), AppPalette.dark.background);

    await open(t, '/');
    expect(mode(t), ThemeMode.dark);
    expect(background(t), AppPalette.dark.background);
    await disposeApp(t, db);
  });

  testWidgets('Світла and an unknown value', (t) async {
    await t.runAsync(() => db.into(db.settings).insert(SettingsCompanion.insert(key: 'theme', value: 'neon')));
    await open(t, '/settings');
    expect(mode(t), ThemeMode.system);
    await tap(t, find.text('Тема'));
    await tap(t, find.text('Світла'));
    expect(mode(t), ThemeMode.light);
    expect(background(t), AppPalette.light.background);
    await disposeApp(t, db);
  });

  testWidgets('calculator keys stay readable in the dark theme', (t) async {
    await t.runAsync(() => db.into(db.settings).insert(SettingsCompanion.insert(key: 'theme', value: 'dark')));
    await open(t, '/calculator?currency=UAH&value=');
    final digit = t.widget<Material>(find.ancestor(of: find.byKey(const Key('calc-1')), matching: find.byType(Material)).first);
    expect(digit.color, AppPalette.dark.card);
    final eq = t.widget<Text>(find.descendant(of: find.byKey(const Key('calc-=')), matching: find.byType(Text)));
    expect(eq.style!.color, AppColors.text, reason: 'dark text on the yellow key');
    await disposeApp(t, db);
  });

  test('screens take theme colours from AppPalette', () {
    final banned = RegExp(
        r'AppColors\.(text|textSecondary|background|card|accentText)\b|Color\(0xFFF3F5F3\)|Color\(0xFFFFEBE5\)');
    final offenders = [
      for (final f in Directory('lib/features').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && banned.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(offenders, isEmpty);
  });
}
