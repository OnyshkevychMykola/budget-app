import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/period/period.dart';
import '../db/app_database.dart';
import 'clock.dart';

class TransferDraft {
  const TransferDraft({
    required this.fromAccountUid,
    required this.toAccountUid,
    required this.fromAmount,
    required this.toAmount,
    required this.date,
    this.comment = '',
  });

  final String fromAccountUid, toAccountUid;

  /// Minor units in the source / target account currency.
  final int fromAmount, toAmount;
  final String date;
  final String comment;
}

class TransferValidationException implements Exception {
  const TransferValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class TransferRepo {
  TransferRepo(this.db, {this.clock = systemClock});

  final AppDatabase db;
  final Clock clock;

  Future<String> create(TransferDraft d) async {
    final uid = const Uuid().v4();
    final row = await _resolve(d);
    final now = stamp(clock);
    await db.into(db.transfers).insert(row.copyWith(uid: Value(uid), created: Value(now), modified: Value(now)));
    return uid;
  }

  Future<void> update(String uid, TransferDraft d) async {
    final row = await _resolve(d);
    await (db.update(db.transfers)..where((t) => t.uid.equals(uid))).write(row.copyWith(modified: Value(stamp(clock))));
  }

  Future<void> remove(String uid) => (db.update(db.transfers)..where((t) => t.uid.equals(uid)))
      .write(TransfersCompanion(isRemoved: const Value(true), modified: Value(stamp(clock))));

  Future<Transfer?> byUid(String uid) =>
      (db.select(db.transfers)..where((t) => t.uid.equals(uid))).getSingleOrNull();

  /// Non-removed transfers (opening balances included) in [p], newest first.
  Stream<List<Transfer>> watchBetween(Period p) => (db.select(db.transfers)
        ..where((t) => t.isRemoved.not() & t.date.isBiggerOrEqualValue(p.from) & t.date.isSmallerOrEqualValue(p.to))
        ..orderBy([
          (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.created, mode: OrderingMode.desc),
        ]))
      .watch();

  Future<TransfersCompanion> _resolve(TransferDraft d) async {
    if (d.fromAccountUid == d.toAccountUid) throw const TransferValidationException('Виберіть різні рахунки');
    if (d.fromAmount <= 0 || d.toAmount <= 0) {
      throw const TransferValidationException('Сума має бути більшою за нуль');
    }
    Future<Account> acc(String uid) => (db.select(db.accounts)..where((a) => a.uid.equals(uid))).getSingle();
    final from = await acc(d.fromAccountUid), to = await acc(d.toAccountUid);
    if (from.currencyCode == to.currencyCode && d.fromAmount != d.toAmount) {
      throw const TransferValidationException('Для рахунків в одній валюті суми мають збігатися');
    }
    return TransfersCompanion(
      fromAccountUid: Value(d.fromAccountUid),
      toAccountUid: Value(d.toAccountUid),
      fromAmount: Value(d.fromAmount),
      fromCurrencyCode: Value(from.currencyCode),
      toAmount: Value(d.toAmount),
      toCurrencyCode: Value(to.currencyCode),
      date: Value(d.date),
      comment: Value(d.comment),
    );
  }
}
