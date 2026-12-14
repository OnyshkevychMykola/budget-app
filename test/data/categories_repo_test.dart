import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/categories_repo.dart';

import '../support/seed.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('recently used first, never used last; archived and removed hidden', () async {
    await seedCategory(db, 'never', 'Expense');
    await seedCategory(db, 'old', 'Expense', lastUse: '2026-12-01');
    await seedCategory(db, 'new', 'Expense', lastUse: '2026-12-05');
    await seedCategory(db, 'arch', 'Expense', lastUse: '2026-12-06', archived: true);
    await seedCategory(db, 'gone', 'Expense', lastUse: '2026-12-06', removed: true);
    await seedCategory(db, 'inc', 'Income', lastUse: '2026-12-06');
    final list = await CategoriesRepo(db).watchByType('Expense').first;
    expect(list.map((c) => c.uid), ['new', 'old', 'never']);
  });

  test('create stamps and returns uid', () async {
    final repo = CategoriesRepo(db, clock: () => DateTime.utc(2026, 12, 7));
    final uid = await repo.create(const CategoryDraft(type: 'Expense', title: 'Кафе', icon: 'forkKnife', color: 1));
    final c = (await repo.byUid(uid))!;
    expect(c.title, 'Кафе');
    expect(c.created, '2026-12-07T00:00:00.000Z');
  });

  test('update, archive and remove stamp modified', () async {
    final repo = CategoriesRepo(db, clock: () => DateTime.utc(2026, 12, 9));
    await seedCategory(db, 'c', 'Expense', title: 'Стара');
    await repo.update('c', const CategoryDraft(type: 'Expense', title: 'Нова', icon: 'car', color: 5, limitAmount: 100000));
    var c = (await repo.byUid('c'))!;
    expect((c.title, c.icon, c.color, c.limitAmount), ('Нова', 'car', 5, 100000));
    expect(c.modified, '2026-12-09T00:00:00.000Z');

    await repo.update('c', const CategoryDraft(type: 'Expense', title: 'Нова', icon: 'car', color: 5));
    expect((await repo.byUid('c'))!.limitAmount, isNull, reason: 'empty limit clears it');

    await db.customStatement("update categories set modified = 'old'");
    await repo.setArchived('c', true);
    c = (await repo.byUid('c'))!;
    expect(c.isArchived, isTrue);
    expect(c.modified, '2026-12-09T00:00:00.000Z');
    expect(await repo.watchByType('Expense').first, isEmpty);
    expect((await repo.watchArchived('Expense').first).map((x) => x.uid), ['c']);

    await db.customStatement("update categories set modified = 'old'");
    await repo.remove('c');
    c = (await repo.byUid('c'))!;
    expect(c.isRemoved, isTrue);
    expect(c.modified, '2026-12-09T00:00:00.000Z');
    expect(await repo.watchArchived('Expense').first, isEmpty);
  });
}
