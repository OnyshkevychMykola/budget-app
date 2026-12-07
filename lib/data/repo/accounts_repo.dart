import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'clock.dart';

export 'clock.dart' show Clock;

/// Editable fields of an account.
class AccountDraft {
  const AccountDraft({
    required this.title,
    required this.icon,
    required this.color,
    required this.currencyCode,
    this.ignoreInBalance = false,
    this.isArchived = false,
    this.comment,
    this.position = 0,
  });

  final String title;
  final String icon;
  final int color;
  final String currencyCode;
  final bool ignoreInBalance;
  final bool isArchived;
  final String? comment;
  final int position;

  AccountDraft copyWith({
    String? title,
    String? icon,
    int? color,
    String? currencyCode,
    bool? ignoreInBalance,
    bool? isArchived,
    String? comment,
    int? position,
  }) =>
      AccountDraft(
        title: title ?? this.title,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        currencyCode: currencyCode ?? this.currencyCode,
        ignoreInBalance: ignoreInBalance ?? this.ignoreInBalance,
        isArchived: isArchived ?? this.isArchived,
        comment: comment ?? this.comment,
        position: position ?? this.position,
      );

  AccountsCompanion _fields() => AccountsCompanion(
        title: Value(title),
        icon: Value(icon),
        color: Value(color),
        currencyCode: Value(currencyCode),
        ignoreInBalance: Value(ignoreInBalance),
        isArchived: Value(isArchived),
        comment: Value(comment),
        position: Value(position),
      );
}

class AccountsRepo {
  AccountsRepo(this.db, {this.clock = systemClock});

  final AppDatabase db;
  final Clock clock;

  Future<String> create(AccountDraft d) async {
    final uid = const Uuid().v4();
    final now = stamp(clock);
    await db.into(db.accounts).insert(d._fields().copyWith(
          uid: Value(uid),
          created: Value(now),
          modified: Value(now),
        ));
    return uid;
  }

  Future<void> update(String uid, AccountDraft d) =>
      (db.update(db.accounts)..where((a) => a.uid.equals(uid)))
          .write(d._fields().copyWith(modified: Value(stamp(clock))));

  Future<void> remove(String uid) =>
      (db.update(db.accounts)..where((a) => a.uid.equals(uid))).write(
          AccountsCompanion(isRemoved: const Value(true), modified: Value(stamp(clock))));

  Stream<List<Account>> watchActive() => (db.select(db.accounts)
        ..where((a) => a.isRemoved.not() & a.isArchived.not())
        ..orderBy([(a) => OrderingTerm(expression: a.position), (a) => OrderingTerm(expression: a.title)]))
      .watch();

  Future<List<Account>> all({bool includeRemoved = false}) {
    final q = db.select(db.accounts);
    if (!includeRemoved) q.where((a) => a.isRemoved.not());
    return q.get();
  }
}
