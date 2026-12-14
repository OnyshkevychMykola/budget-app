import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'clock.dart';

class CategoryDraft {
  const CategoryDraft({
    required this.type,
    required this.title,
    required this.icon,
    required this.color,
    this.limitAmount,
    this.position = 0,
  });

  /// `Expense` or `Income`.
  final String type;
  final String title;
  final String icon;
  final int color;
  final int? limitAmount;
  final int position;
}

class CategoriesRepo {
  CategoriesRepo(this.db, {this.clock = systemClock});

  final AppDatabase db;
  final Clock clock;

  Future<String> create(CategoryDraft d) async {
    final uid = const Uuid().v4();
    final now = stamp(clock);
    await db.into(db.categories).insert(CategoriesCompanion.insert(
          uid: uid,
          created: now,
          modified: now,
          type: d.type,
          title: d.title,
          icon: d.icon,
          color: d.color,
          limitAmount: Value(d.limitAmount),
          position: Value(d.position),
        ));
    return uid;
  }

  /// Active categories of [type]: recently used first, never used last,
  /// then by position and title.
  Stream<List<Category>> watchByType(String type) => (db.select(db.categories)
        ..where((c) => c.type.equals(type) & c.isRemoved.not() & c.isArchived.not())
        ..orderBy([
          (c) => OrderingTerm(expression: c.lastUse.isNull()),
          (c) => OrderingTerm(expression: c.lastUse, mode: OrderingMode.desc),
          (c) => OrderingTerm(expression: c.position),
          (c) => OrderingTerm(expression: c.title),
        ]))
      .watch();

  /// Archived (not removed) categories of [type], by position and title.
  Stream<List<Category>> watchArchived(String type) => (db.select(db.categories)
        ..where((c) => c.type.equals(type) & c.isRemoved.not() & c.isArchived)
        ..orderBy([(c) => OrderingTerm(expression: c.position), (c) => OrderingTerm(expression: c.title)]))
      .watch();

  /// Edits title, icon, colour and limit; the type never changes.
  Future<void> update(String uid, CategoryDraft d) =>
      (db.update(db.categories)..where((c) => c.uid.equals(uid))).write(CategoriesCompanion(
        title: Value(d.title),
        icon: Value(d.icon),
        color: Value(d.color),
        limitAmount: Value(d.limitAmount),
        position: Value(d.position),
        modified: Value(stamp(clock)),
      ));

  Future<void> setArchived(String uid, bool archived) =>
      (db.update(db.categories)..where((c) => c.uid.equals(uid)))
          .write(CategoriesCompanion(isArchived: Value(archived), modified: Value(stamp(clock))));

  Future<void> remove(String uid) => (db.update(db.categories)..where((c) => c.uid.equals(uid)))
      .write(CategoriesCompanion(isRemoved: const Value(true), modified: Value(stamp(clock))));

  Future<Category?> byUid(String uid) =>
      (db.select(db.categories)..where((c) => c.uid.equals(uid))).getSingleOrNull();
}
