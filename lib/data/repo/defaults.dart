import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'clock.dart';

class DefaultCategory {
  const DefaultCategory(this.type, this.title, this.icon, this.color);
  final String type, title, icon;
  final int color;
}

/// The old app's starter set (UI-SPEC §3.3), in display order.
const kDefaultCategories = [
  DefaultCategory('Expense', "Здоров'я", 'heartbeat', 0xFFF4333F),
  DefaultCategory('Expense', 'Дозвілля', 'wallet', 0xFF43BEA8),
  DefaultCategory('Expense', 'Дім', 'house', 0xFFFB8A35),
  DefaultCategory('Expense', 'Кафе', 'forkKnife', 0xFFA98AD8),
  DefaultCategory('Expense', 'Освіта', 'graduationCap', 0xFF4A94E0),
  DefaultCategory('Expense', 'Подарунки', 'gift', 0xFFE05C94),
  DefaultCategory('Expense', 'Продукти харчування', 'shoppingCart', 0xFF6AAE43),
  DefaultCategory('Expense', "Сім'я", 'users', 0xFFF0B20C),
  DefaultCategory('Expense', 'Тренування', 'barbell', 0xFFE8701E),
  DefaultCategory('Expense', 'Транспорт', 'bus', 0xFF2F7AD1),
  DefaultCategory('Expense', 'Інше', 'question', 0xFF8A8A8A),
  DefaultCategory('Income', 'Заробітна плата', 'money', 0xFF2F7AD1),
  DefaultCategory('Income', 'Подарунок', 'gift', 0xFFE05C94),
  DefaultCategory('Income', 'Відсотки', 'percent', 0xFF6AAE43),
  DefaultCategory('Income', 'Інше', 'question', 0xFF6AAE43),
];

/// Prepares an empty database for use without an import: the main UAH
/// account, the default categories and the base currency. Each part is
/// added only when missing, inside one transaction, so repeated calls
/// (double taps included) never duplicate anything.
Future<void> seedFreshStart(AppDatabase db, {Clock clock = systemClock}) => db.transaction(() async {
      final now = stamp(clock);
      final hasAccount = await (db.select(db.accounts)..where((a) => a.isRemoved.not())..limit(1)).getSingleOrNull();
      if (hasAccount == null) {
        await db.into(db.accounts).insert(AccountsCompanion.insert(
              uid: const Uuid().v4(),
              created: now,
              modified: now,
              title: 'Головний',
              icon: 'money',
              color: 0xFF9BB38C,
              currencyCode: 'UAH',
            ));
      }
      final hasCategory =
          await (db.select(db.categories)..where((c) => c.isRemoved.not())..limit(1)).getSingleOrNull();
      if (hasCategory == null) {
        for (final (i, c) in kDefaultCategories.indexed) {
          await db.into(db.categories).insert(CategoriesCompanion.insert(
                uid: const Uuid().v4(),
                created: now,
                modified: now,
                type: c.type,
                title: c.title,
                icon: c.icon,
                color: c.color,
                position: Value(i),
              ));
        }
      }
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: 'defaultCurrency', value: 'UAH'),
            mode: InsertMode.insertOrIgnore,
          );
    });
