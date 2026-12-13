import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/defaults.dart';

import '../support/seed.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('seeds one account and the 15 default categories, once', () async {
    await seedFreshStart(db);
    await seedFreshStart(db);
    final accounts = await db.select(db.accounts).get();
    expect(accounts.map((a) => (a.title, a.currencyCode)), [('Головний', 'UAH')]);
    final cats = await db.select(db.categories).get();
    expect(cats, hasLength(15));
    expect(cats.where((c) => c.type == 'Expense').map((c) => c.title).toList()..sort(), [
      'Дім', 'Дозвілля', 'Здоров\'я', 'Інше', 'Кафе', 'Освіта', 'Подарунки', 'Продукти харчування', 'Сім\'я',
      'Транспорт', 'Тренування',
    ]..sort());
    expect(cats.where((c) => c.type == 'Income').map((c) => c.title).toSet(),
        {'Заробітна плата', 'Подарунок', 'Відсотки', 'Інше'});
    final s = await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingle();
    expect(s.value, 'UAH');
  });

  test('an imported database is left alone', () async {
    await seedAccount(db, 'main', 'UAH', title: 'Моно');
    await seedCategory(db, 'cafe1', 'Expense');
    await seedFreshStart(db);
    expect(await db.select(db.accounts).get(), hasLength(1));
    expect(await db.select(db.categories).get(), hasLength(1));
  });

  test('default category icons exist', () {
    expect(kDefaultCategories.map((c) => c.icon).toSet().difference(knownIconKeysForTest), isEmpty);
  });
}

const knownIconKeysForTest = {
  'heartbeat', 'wallet', 'house', 'forkKnife', 'graduationCap', 'gift', 'shoppingCart', 'users', 'barbell', 'bus',
  'question', 'money', 'percent',
};
