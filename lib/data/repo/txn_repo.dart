import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/convert.dart';
import '../../core/period/period.dart';
import '../db/app_database.dart';
import 'clock.dart';

/// What the user enters: [amount] (> 0) in [currencyCode] minor units.
class TxnDraft {
  const TxnDraft({
    required this.type,
    required this.accountUid,
    required this.date,
    required this.amount,
    required this.currencyCode,
    this.categoryUid,
    this.comment = '',
  });

  /// `Expense` or `Income`.
  final String type;
  final String accountUid;
  final String? categoryUid;
  final String date;
  final int amount;
  final String currencyCode;
  final String comment;
}

class MissingRateException implements Exception {
  const MissingRateException(this.from, this.to);
  final String from, to;
  String get message => 'Немає курсу $from → $to';
  @override
  String toString() => message;
}

class TxnRepo {
  TxnRepo(this.db, {this.clock = systemClock});

  final AppDatabase db;
  final Clock clock;

  /// [uid] and [at] (created = modified) are given only by callers that
  /// must produce the same row on every phone (auto-added payments).
  Future<String> create(TxnDraft d, {String? uid, String? at}) async {
    final id = uid ?? const Uuid().v4();
    await db.transaction(() async {
      final now = at ?? stamp(clock);
      await db.into(db.txns).insert((await _resolve(d)).copyWith(
            uid: Value(id),
            created: Value(now),
            modified: Value(now),
          ));
      await _touchCategory(d.categoryUid, d.date, increment: 1);
    });
    return id;
  }

  /// Updates a transaction. When amount, currency and account are unchanged
  /// the stored amounts are kept as they are (spec §5.2: the account amount
  /// is the source of truth and the base amount is fixed at the operation),
  /// so editing a comment never re-prices an old foreign-currency expense.
  Future<void> update(String uid, TxnDraft d) => db.transaction(() async {
        final old = await byUid(uid);
        final sameMoney = old != null &&
            old.accountUid == d.accountUid &&
            (old.realCurrencyCode ?? old.accountCurrencyCode) == d.currencyCode &&
            (old.amountInRealCurrency ?? old.amountInAccountCurrency) == d.amount;
        final row = sameMoney
            ? TxnsCompanion(
                type: Value(d.type),
                categoryUid: Value(d.categoryUid),
                date: Value(d.date),
                comment: Value(d.comment),
              )
            : await _resolve(d);
        await (db.update(db.txns)..where((t) => t.uid.equals(uid))).write(row.copyWith(modified: Value(stamp(clock))));
        final moved = old != null && old.categoryUid != d.categoryUid;
        if (moved) await _touchCategory(old.categoryUid, null, increment: -1);
        await _touchCategory(d.categoryUid, d.date, increment: moved ? 1 : 0);
      });

  Future<void> remove(String uid) => (db.update(db.txns)..where((t) => t.uid.equals(uid)))
      .write(TxnsCompanion(isRemoved: const Value(true), modified: Value(stamp(clock))));

  /// Copies the stored amounts as they are, with a new uid and [date].
  Future<String> duplicate(String uid, {required String date}) async {
    final src = (await byUid(uid))!;
    final copy = const Uuid().v4();
    await db.transaction(() async {
      final now = stamp(clock);
      await db.into(db.txns).insert(src.toCompanion(false).copyWith(
            uid: Value(copy),
            created: Value(now),
            modified: Value(now),
            date: Value(date),
            isRemoved: const Value(false),
          ));
      await _touchCategory(src.categoryUid, date, increment: 1);
    });
    return copy;
  }

  Future<Txn?> byUid(String uid) => (db.select(db.txns)..where((t) => t.uid.equals(uid))).getSingleOrNull();

  /// Account of the newest live transaction whose account is still active
  /// (not removed, not archived); by date, then created.
  Future<String?> lastUsedAccountUid() async {
    final row = await db.customSelect(
      'SELECT t.account_uid AS uid FROM txns t JOIN accounts a ON a.uid = t.account_uid '
      'WHERE t.is_removed = 0 AND a.is_removed = 0 AND a.is_archived = 0 '
      'ORDER BY t.date DESC, t.created DESC LIMIT 1',
      readsFrom: {db.txns, db.accounts},
    ).getSingleOrNull();
    return row?.read<String>('uid');
  }

  Stream<Txn?> watchByUid(String uid) =>
      (db.select(db.txns)..where((t) => t.uid.equals(uid))).watchSingleOrNull();

  /// Non-removed transactions in [p], newest first.
  Stream<List<Txn>> watchBetween(Period p, {String? type, String? accountUid, String? categoryUid}) {
    final q = db.select(db.txns)
      ..where((t) {
        var e = t.isRemoved.not() & t.date.isBiggerOrEqualValue(p.from) & t.date.isSmallerOrEqualValue(p.to);
        if (type != null) e = e & t.type.equals(type);
        if (accountUid != null) e = e & t.accountUid.equals(accountUid);
        if (categoryUid != null) e = e & t.categoryUid.equals(categoryUid);
        return e;
      })
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.created, mode: OrderingMode.desc),
      ]);
    return q.watch();
  }

  /// Turns a draft into the three stored amounts (spec §5.2).
  Future<TxnsCompanion> _resolve(TxnDraft d) async {
    if (d.amount <= 0) throw ArgumentError.value(d.amount, 'amount', 'Сума має бути більшою за нуль');
    final account = await (db.select(db.accounts)..where((a) => a.uid.equals(d.accountUid))).getSingle();
    final base = (await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingleOrNull())
            ?.value ??
        'UAH';
    final rates = {
      for (final r in await (db.select(db.rates)..where((r) => r.toCode.equals(base))).get()) r.fromCode: r.value,
    };
    int convert(String to) {
      if (d.currencyCode == to) return d.amount;
      final rate = crossRate(d.currencyCode, to, rates, base);
      if (rate == null) throw MissingRateException(d.currencyCode, to);
      return convertMinor(d.amount, d.currencyCode, to, rate);
    }

    final foreign = d.currencyCode != account.currencyCode;
    return TxnsCompanion(
      type: Value(d.type),
      accountUid: Value(d.accountUid),
      categoryUid: Value(d.categoryUid),
      date: Value(d.date),
      amountInAccountCurrency: Value(convert(account.currencyCode)),
      accountCurrencyCode: Value(account.currencyCode),
      amountInRealCurrency: Value(foreign ? d.amount : null),
      realCurrencyCode: Value(foreign ? d.currencyCode : null),
      amountInDefaultCurrency: Value(convert(base)),
      comment: Value(d.comment),
    );
  }

  /// Adds [increment] to the category's use count and moves `lastUse`
  /// forward to [date] (null leaves it).
  Future<void> _touchCategory(String? uid, String? date, {required int increment}) async {
    if (uid == null) return;
    final c = await (db.select(db.categories)..where((c) => c.uid.equals(uid))).getSingleOrNull();
    if (c == null) return;
    final last = date != null && (c.lastUse == null || date.compareTo(c.lastUse!) > 0) ? date : c.lastUse;
    await (db.update(db.categories)..where((x) => x.uid.equals(uid))).write(CategoriesCompanion(
      lastUse: Value(last),
      // Usage counters are local-only: no `modified` bump, so they never win a sync.
      useCount: Value((c.useCount + increment).clamp(0, 1 << 31)),
    ));
  }
}
