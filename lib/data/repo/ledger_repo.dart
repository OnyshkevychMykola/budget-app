import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'clock.dart';

/// Read access to the money ledger (transactions, transfers, rates).
/// Write paths for transactions/transfers arrive with the screens in Plan 2.
class LedgerRepo {
  LedgerRepo(this.db, {this.clock = systemClock});

  final AppDatabase db;
  final Clock clock;

  /// Non-removed transactions with `fromDate <= date <= toDate`.
  Future<List<Txn>> txnsBetween(String fromDate, String toDate) =>
      (db.select(db.txns)
            ..where((t) =>
                t.isRemoved.not() & t.date.isBiggerOrEqualValue(fromDate) & t.date.isSmallerOrEqualValue(toDate)))
          .get();

  Future<List<Txn>> txnsAll() => (db.select(db.txns)..where((t) => t.isRemoved.not())).get();

  Future<List<Transfer>> transfersAll() =>
      (db.select(db.transfers)..where((t) => t.isRemoved.not())).get();

  /// Rates into [toCode], keyed by the source currency code.
  Future<Map<String, double>> ratesTo(String toCode) async {
    final rows = await (db.select(db.rates)..where((r) => r.toCode.equals(toCode))).get();
    return {for (final r in rows) r.fromCode: r.value};
  }

  Future<void> upsertRate(String from, String to, double value, String source) =>
      db.into(db.rates).insertOnConflictUpdate(RatesCompanion.insert(
            fromCode: from,
            toCode: to,
            value: value,
            modified: stamp(clock),
            source: source,
          ));
}
