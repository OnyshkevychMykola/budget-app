import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/period.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/settings_repo.dart';

void main() {
  late AppDatabase db;
  late SettingsRepo repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepo(db);
  });
  tearDown(() => db.close());

  test('defaults', () async {
    expect(await repo.firstWeekday(), DateTime.monday);
    expect(await repo.defaultPeriod(), PeriodKind.week);
    expect(await repo.theme(), AppTheme.system);
    expect(await repo.pinHash(), isNull);
    expect(await repo.pinSalt(), isNull);
    expect(await repo.ratesUpdatedAt(), isNull);
  });

  test('round trips', () async {
    await repo.setFirstWeekday(DateTime.sunday);
    await repo.setDefaultPeriod(PeriodKind.month);
    await repo.setTheme(AppTheme.dark);
    await repo.setPin('h', 's');
    final at = DateTime.utc(2026, 12, 14, 8, 30);
    await repo.setRatesUpdatedAt(at);
    expect(await repo.firstWeekday(), DateTime.sunday);
    expect(await repo.defaultPeriod(), PeriodKind.month);
    expect(await repo.theme(), AppTheme.dark);
    expect(await repo.pinHash(), 'h');
    expect(await repo.pinSalt(), 's');
    expect(await repo.ratesUpdatedAt(), at);
    await repo.setPin('h2', 's2');
    expect(await repo.pinHash(), 'h2');
    await repo.clearPin();
    expect(await repo.pinHash(), isNull);
    expect(await repo.pinSalt(), isNull);
  });

  test('unknown stored values fall back to defaults', () async {
    await db.into(db.settings).insert(SettingsCompanion.insert(key: 'theme', value: 'neon'));
    await db.into(db.settings).insert(SettingsCompanion.insert(key: 'firstWeekday', value: 'x'));
    expect(await repo.theme(), AppTheme.system);
    expect(await repo.firstWeekday(), DateTime.monday);
  });

  test('watchAll emits the map and updates', () async {
    final it = StreamIterator(repo.watchAll());
    expect(await it.moveNext(), isTrue);
    expect(it.current, isEmpty);
    await repo.setTheme(AppTheme.light);
    expect(await it.moveNext(), isTrue);
    expect(it.current['theme'], 'light');
    await it.cancel();
  });
}
