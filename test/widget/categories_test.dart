import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/app/icons.dart';
import 'package:obr_budget/app/theme.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/categories_repo.dart';
import 'package:obr_budget/features/categories/category_form_screen.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

const nb = '\u00A0';

void main() {
  late AppDatabase db;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  Future<void> open(WidgetTester t, String location, {Future<void> Function()? seed}) async {
    db = AppDatabase(NativeDatabase.memory());
    if (seed != null) await t.runAsync(seed);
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

  Future<List<Category>> cats(WidgetTester t) async => (await t.runAsync(() => db.select(db.categories).get()))!;

  test('every category icon key resolves to a real icon', () {
    expect(kCategoryIconKeys.length, greaterThanOrEqualTo(60));
    expect(kCategoryIconKeys.toSet().length, kCategoryIconKeys.length);
    for (final k in kCategoryIconKeys.where((k) => k != 'question')) {
      expect(iconFor(k), isNot(AppIcons.question), reason: k);
    }
  });

  testWidgets('grid by type, archive section, new category shows up in the grid and the txn form', (t) async {
    await open(t, '/categories', seed: () async {
      await seedAccount(db, 'card', 'UAH');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      await seedCategory(db, 'old', 'Expense', title: 'Стара', archived: true);
      await seedCategory(db, 'gone', 'Expense', title: 'Видалена', removed: true);
      await seedCategory(db, 'sal', 'Income', title: 'Зарплата');
    });
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('Зарплата'), findsNothing);
    expect(find.text('Видалена'), findsNothing);
    expect(find.text('Архів (1)'), findsOneWidget);
    await tap(t, find.text('ДОХІД'));
    expect(find.text('Зарплата'), findsOneWidget);
    await tap(t, find.text('ВИТРАТИ'));

    await tap(t, find.byType(FloatingActionButton));
    expect(find.text('Нова категорія'), findsOneWidget);
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    expect(find.text('Введіть назву категорії'), findsOneWidget);
    await t.enterText(find.byKey(const Key('title')), 'Спорт');
    await t.enterText(find.byKey(const Key('limit')), '1500');
    await tap(t, find.byKey(const Key('icon-barbell')));
    await tap(t, find.byKey(const Key('color-2')));
    await tap(t, find.widgetWithText(FilledButton, 'Додати'));
    final c = (await cats(t)).firstWhere((x) => x.title == 'Спорт');
    expect(c.type, 'Expense');
    expect(c.limitAmount, 150000);
    expect(c.color, kCategoryColors[2]);
    expect(find.text('Категорії'), findsWidgets);
    expect(find.text('Спорт'), findsOneWidget);

    await tap(t, find.text('Спорт'));
    expect(find.text('Редагувати категорію'), findsOneWidget);
    expect(find.text('Тип'), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('new category appears in the transaction form; archived one does not', (t) async {
    await open(t, '/tx/new', seed: () async {
      await seedAccount(db, 'card', 'UAH');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      await seedCategory(db, 'old', 'Expense', title: 'Стара', archived: true);
    });
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('Стара'), findsNothing);
    await t.runAsync(() => CategoriesRepo(db)
        .create(const CategoryDraft(type: 'Expense', title: 'Спорт', icon: 'barbell', color: 1)));
    await settleDb(t);
    expect(find.text('Спорт'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('edit, archive, restore and delete with confirmation', (t) async {
    await open(t, '/categories/cafe/edit', seed: () async {
      await seedAccount(db, 'card', 'UAH');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      await seedTxn(db, 'x', 'Expense', 'card', 'cafe', '2026-12-05', 5000);
    });
    expect(find.text('Редагувати категорію'), findsOneWidget);
    await t.enterText(find.byKey(const Key('title')), 'Кав’ярня');
    await tap(t, find.widgetWithText(FilledButton, 'Зберегти'));
    expect((await cats(t)).single.title, 'Кав’ярня');

    await tap(t, find.text('Кав’ярня'));
    await tap(t, find.text('В АРХІВ'));
    expect((await cats(t)).single.isArchived, isTrue);
    expect(find.text('Архів (1)'), findsOneWidget);

    await tap(t, find.text('Архів (1)'));
    await tap(t, find.text('Кав’ярня'));
    expect(find.text('З АРХІВУ'), findsOneWidget);
    await tap(t, find.text('ВИДАЛИТИ'));
    expect(find.text('Видалити категорію? Операції залишаться з її назвою.'), findsOneWidget);
    await tap(t, find.text('НІ'));
    expect((await cats(t)).single.isRemoved, isFalse);
    await tap(t, find.text('ВИДАЛИТИ'));
    await tap(t, find.text('ТАК'));
    expect((await cats(t)).single.isRemoved, isTrue);
    await disposeApp(t, db);
  });

  testWidgets('a removed category keeps its name on old transactions', (t) async {
    await open(t, '/transactions', seed: () async {
      await seedAccount(db, 'card', 'UAH');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе', removed: true);
      await seedTxn(db, 'x', 'Expense', 'card', 'cafe', '2026-12-08', 5000);
    });
    expect(find.text('Кафе'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('home month row shows the limit, red when exceeded', (t) async {
    await open(t, '/', seed: () async {
      await seedAccount(db, 'card', 'UAH');
      await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
      await db.customStatement('update categories set limit_amount = 100000 where uid = ?', ['cafe']);
      await seedTxn(db, 'x', 'Expense', 'card', 'cafe', '2026-12-05', 120000);
    });
    expect(find.text('з 1${nb}000$nb₴'), findsNothing, reason: 'week view has no limit hint');
    await tap(t, find.text('Місяць'));
    expect(find.text('з 1${nb}000$nb₴'), findsOneWidget);
    final amount = t.widget<Text>(find.descendant(of: find.byType(ListTile), matching: find.text('1${nb}200$nb₴')));
    expect(amount.style?.color, AppColors.error);
    await disposeApp(t, db);
  });
}
