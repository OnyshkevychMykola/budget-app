import 'package:drift/drift.dart';

import '../../core/balance/balance.dart';
import '../db/app_database.dart';
import 'icon_map.dart';
import 'legacy_models.dart';

class ImportPreview {
  const ImportPreview({
    required this.newAccounts,
    required this.existingAccounts,
    required this.newCategories,
    required this.existingCategories,
    required this.newTxns,
    required this.existingTxns,
    required this.newTransfers,
    required this.existingTransfers,
    required this.skippedWithoutAccount,
  });

  final int newAccounts, existingAccounts, newCategories, existingCategories;
  final int newTxns, existingTxns, newTransfers, existingTransfers, skippedWithoutAccount;
}

/// An account whose computed balance differs from the old app's cache.
class BalanceMismatch {
  const BalanceMismatch({required this.accountUid, required this.ours, required this.legacy});
  final String accountUid;
  final int ours, legacy;
}

class ImportResult {
  const ImportResult({
    required this.counts,
    required this.balances,
    required this.totalInBase,
    this.mismatches = const [],
  });

  final ImportPreview counts;

  /// Non-removed accounts whose balance disagrees with the old app.
  final List<BalanceMismatch> mismatches;

  /// Balance per non-removed account, in the account's currency minor units.
  final Map<String, int> balances;
  final int totalInBase;
}

/// Imports a legacy backup idempotently: rows are upserted by `uid`, and an
/// existing row is overwritten only when the incoming `modified` is newer.
class LegacyImporter {
  LegacyImporter(this.db);

  final AppDatabase db;

  Future<ImportPreview> preview(LegacyBackup b) async {
    final acc = await _uids(db.accounts.actualTableName);
    final cat = await _uids(db.categories.actualTableName);
    final txn = await _uids(db.txns.actualTableName);
    final tr = await _uids(db.transfers.actualTableName);
    final txns = b.txns.where((t) => t.accountUid != null);
    final transfers = b.transfers.where((t) => t.toAccountUid != null);
    return ImportPreview(
      newAccounts: b.accounts.where((a) => !acc.contains(a.uid)).length,
      existingAccounts: b.accounts.where((a) => acc.contains(a.uid)).length,
      newCategories: b.categories.where((c) => !cat.contains(c.uid)).length,
      existingCategories: b.categories.where((c) => cat.contains(c.uid)).length,
      newTxns: txns.where((t) => !txn.contains(t.uid)).length,
      existingTxns: txns.where((t) => txn.contains(t.uid)).length,
      newTransfers: transfers.where((t) => !tr.contains(t.uid)).length,
      existingTransfers: transfers.where((t) => tr.contains(t.uid)).length,
      skippedWithoutAccount: b.txns.length - txns.length + b.transfers.length - transfers.length,
    );
  }

  Future<ImportResult> apply(LegacyBackup b) async {
    final counts = await preview(b);
    await db.transaction(() async {
      for (final a in b.accounts) {
        await _upsert(db.accounts, a.uid, a.modified, _account(a));
      }
      for (final c in b.categories) {
        await _upsert(db.categories, c.uid, c.modified, _category(c));
      }
      for (final t in b.txns) {
        if (t.accountUid == null) continue;
        await _upsert(db.txns, t.uid, t.modified, _txn(t));
      }
      for (final t in b.transfers) {
        if (t.toAccountUid == null) continue;
        await _upsert(db.transfers, t.uid, t.modified, _transfer(t));
      }
      for (final r in b.rates) {
        await db.into(db.rates).insertOnConflictUpdate(RatesCompanion.insert(
              fromCode: r.from,
              toCode: r.to,
              value: r.value,
              modified: DateTime.now().toUtc().toIso8601String(),
              source: 'import',
            ));
      }
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: 'defaultCurrency', value: b.defaultCurrency),
            mode: InsertMode.insertOrIgnore,
          );
    });
    return _summary(counts, b.legacyBalances);
  }

  Future<Set<String>> _uids(String table) async =>
      (await db.customSelect('select uid from $table').get()).map((r) => r.read<String>('uid')).toSet();

  /// Inserts, or replaces when [modified] is newer than the stored row.
  Future<void> _upsert<T extends Table, D>(
      TableInfo<T, D> table, String uid, String modified, Insertable<D> row) async {
    final existing = await db
        .customSelect('select modified from ${table.actualTableName} where uid = ?', variables: [Variable(uid)])
        .getSingleOrNull();
    if (existing == null) {
      await db.into(table).insert(row);
    } else if (modified.compareTo(existing.read<String>('modified')) > 0) {
      await db.into(table).insertOnConflictUpdate(row);
    }
  }

  AccountsCompanion _account(LegacyAccount a) => AccountsCompanion.insert(
        uid: a.uid,
        created: a.created,
        modified: a.modified,
        title: a.title.trim().isNotEmpty ? a.title : (a.uid == 'main' ? 'Головний' : 'Без назви'),
        icon: mapLegacyIcon(a.icon),
        color: a.color,
        currencyCode: a.currencyCode,
        ignoreInBalance: Value(a.ignoreInBalance),
        isArchived: Value(a.isArchived || !a.isActive),
        comment: Value(a.comment),
        position: Value(a.position),
        isRemoved: Value(a.isRemoved),
      );

  CategoriesCompanion _category(LegacyCategory c) => CategoriesCompanion.insert(
        uid: c.uid,
        created: c.created,
        modified: c.modified,
        type: c.type,
        title: c.title,
        icon: mapLegacyIcon(c.icon),
        color: c.color,
        limitAmount: Value(c.limitAmount),
        position: Value(c.position),
        useCount: Value(c.useCount),
        lastUse: Value(c.lastUse),
        isArchived: Value(c.isArchived),
        isRemoved: Value(c.isRemoved),
      );

  TxnsCompanion _txn(LegacyTxn t) {
    String accCur;
    int accAmount;
    String? realCur = t.realCurrencyCode;
    int? realAmount = t.amountInRealCurrency;
    if (t.accountCurrencyCode != null && t.amountInAccountCurrency != null) {
      accCur = t.accountCurrencyCode!;
      accAmount = t.amountInAccountCurrency!;
    } else if (t.realCurrencyCode != null && t.amountInRealCurrency != null) {
      // Legacy rows where only the real currency was stored: it is the
      // account currency.
      accCur = t.realCurrencyCode!;
      accAmount = t.amountInRealCurrency!;
      realCur = null;
      realAmount = null;
    } else {
      throw LegacyBackupException('Пошкоджена операція ${t.uid}: немає суми.');
    }
    return TxnsCompanion.insert(
      uid: t.uid,
      created: t.created,
      modified: t.modified,
      type: t.type,
      accountUid: t.accountUid!,
      categoryUid: Value(t.categoryUid),
      date: t.date,
      amountInAccountCurrency: accAmount,
      accountCurrencyCode: accCur,
      amountInRealCurrency: Value(realAmount),
      realCurrencyCode: Value(realCur),
      amountInDefaultCurrency: t.amountInDefaultCurrency,
      comment: Value(t.comment),
      isRemoved: Value(t.isRemoved),
    );
  }

  TransfersCompanion _transfer(LegacyTransfer t) => TransfersCompanion.insert(
        uid: t.uid,
        created: t.created,
        modified: t.modified,
        fromAccountUid: Value(t.fromAccountUid),
        toAccountUid: t.toAccountUid!,
        fromAmount: t.fromAmount,
        fromCurrencyCode: t.fromCurrencyCode,
        toAmount: t.toAmount,
        toCurrencyCode: t.toCurrencyCode,
        date: t.date,
        comment: Value(t.comment),
        isRemoved: Value(t.isRemoved),
      );

  Future<ImportResult> _summary(ImportPreview counts, Map<String, int> legacy) async {
    final accounts = await (db.select(db.accounts)..where((a) => a.isRemoved.not())).get();
    final txns = await db.select(db.txns).get();
    final transfers = await db.select(db.transfers).get();
    final base = (await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingleOrNull())
            ?.value ??
        'UAH';
    final rates = await (db.select(db.rates)..where((r) => r.toCode.equals(base))).get();

    final accRecs = [
      for (final a in accounts)
        AccountRec(uid: a.uid, currencyCode: a.currencyCode, ignoreInBalance: a.ignoreInBalance),
    ];
    final balances = accountBalances(
      accRecs,
      [
        for (final t in txns)
          TxnRec(
            accountUid: t.accountUid,
            type: t.type,
            amountInAccountCurrency: t.amountInAccountCurrency,
            amountInDefaultCurrency: t.amountInDefaultCurrency,
            categoryUid: t.categoryUid,
            date: t.date,
            isRemoved: t.isRemoved,
          ),
      ],
      [
        for (final t in transfers)
          TransferRec(
            fromAccountUid: t.fromAccountUid,
            toAccountUid: t.toAccountUid,
            fromAmount: t.fromAmount,
            toAmount: t.toAmount,
            date: t.date,
            isRemoved: t.isRemoved,
          ),
      ],
    );
    final rateMap = {for (final r in rates) r.fromCode: r.value};
    final total = totalInBase(balances, accRecs, base, (code) => rateMap[code] ?? 0);
    final mismatches = [
      for (final a in accounts)
        if (legacy.containsKey(a.uid) && legacy[a.uid] != balances[a.uid])
          BalanceMismatch(accountUid: a.uid, ours: balances[a.uid] ?? 0, legacy: legacy[a.uid]!),
    ];
    return ImportResult(counts: counts, balances: balances, totalInBase: total, mismatches: mismatches);
  }
}
