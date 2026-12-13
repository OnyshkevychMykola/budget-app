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
}
