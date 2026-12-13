import 'package:drift/drift.dart';
import 'package:obr_budget/data/db/app_database.dart';

const t0 = '2026-12-01T10:00:00.000Z';

Future<void> seedAccount(AppDatabase db, String uid, String currency, {String? title, bool archived = false}) =>
    db.into(db.accounts).insert(AccountsCompanion.insert(
          uid: uid,
          created: t0,
          modified: t0,
          title: title ?? uid,
          icon: 'money',
          color: 0xFF9BB38C,
          currencyCode: currency,
          isArchived: Value(archived),
        ));

Future<void> seedCategory(AppDatabase db, String uid, String type,
        {String? title, String? lastUse, bool archived = false, bool removed = false, int position = 0}) =>
    db.into(db.categories).insert(CategoriesCompanion.insert(
          uid: uid,
          created: t0,
          modified: t0,
          type: type,
          title: title ?? uid,
          icon: 'question',
          color: 0xFF8A8A8A,
          lastUse: Value(lastUse),
          isArchived: Value(archived),
          isRemoved: Value(removed),
          position: Value(position),
        ));

Future<void> seedRate(AppDatabase db, String from, String to, double value) => db
    .into(db.rates)
    .insert(RatesCompanion.insert(fromCode: from, toCode: to, value: value, modified: t0, source: 'manual'));
