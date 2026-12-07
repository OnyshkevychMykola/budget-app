import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../repo/summary.dart';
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
  const BalanceMismatch({
    required this.accountUid,
    required this.title,
    required this.currencyCode,
    required this.ours,
    required this.legacy,
  });
  final String accountUid, title, currencyCode;
  final int ours, legacy;
}

class ImportResult {
  const ImportResult({
    required this.counts,
    required this.balances,
    required this.totalInBase,
    this.missingRates = const {},
    this.mismatches = const [],
  });

  /// Currencies with money but no rate; left out of [totalInBase].
  final Set<String> missingRates;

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
    final currencyOf = {for (final a in b.accounts) a.uid: a.currencyCode};
    await db.transaction(() async {
      for (final a in b.accounts) {
        await _upsert(db.accounts, a.uid, a.modified, _account(a));
      }
      for (final c in b.categories) {
        await _upsert(db.categories, c.uid, c.modified, _category(c));
      }
      for (final t in b.txns) {
        if (t.accountUid == null) continue;
        await _upsert(db.txns, t.uid, t.modified, _txn(t, currencyOf[t.accountUid]));
      }
      for (final t in b.transfers) {
        if (t.toAccountUid == null) continue;
        await _upsert(db.transfers, t.uid, t.modified, _transfer(t, currencyOf));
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

  TxnsCompanion _txn(LegacyTxn t, String? accountCurrency) {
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
    if (t.amountInDefaultCurrency == null) {
      throw LegacyBackupException('Пошкоджена операція ${t.uid}: немає суми в основній валюті.');
    }
    if (accountCurrency != null && accCur != accountCurrency) {
      throw LegacyBackupException(
          'Пошкоджена операція ${t.uid}: валюта $accCur не збігається з валютою рахунку $accountCurrency.');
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
      amountInDefaultCurrency: t.amountInDefaultCurrency!,
      comment: Value(t.comment),
      isRemoved: Value(t.isRemoved),
    );
  }

  /// Resolves the old app's same-currency shorthand (receiver side empty)
  /// and refuses anything that cannot be a real transfer.
  TransfersCompanion _transfer(LegacyTransfer t, Map<String, String> currencyOf) {
    LegacyBackupException bad(String why) => LegacyBackupException('Пошкоджений переказ ${t.uid}: $why.');
    final fromAmount = t.fromAmount ?? (throw bad('немає суми відправника'));
    final fromCur = t.fromCurrencyCode ??
        (t.fromAccountUid != null ? currencyOf[t.fromAccountUid] : null) ??
        (throw bad('немає валюти відправника'));
    final toAccountCur = currencyOf[t.toAccountUid];
    int toAmount;
    String toCur;
    if (t.toAmount != null) {
      toAmount = t.toAmount!;
      toCur = t.toCurrencyCode ?? toAccountCur ?? fromCur;
    } else {
      if (toAccountCur != null && toAccountCur != fromCur) {
        throw bad('немає суми отримувача для переказу $fromCur → $toAccountCur');
      }
      toAmount = fromAmount;
      toCur = fromCur;
    }
    return TransfersCompanion.insert(
      uid: t.uid,
      created: t.created,
      modified: t.modified,
      fromAccountUid: Value(t.fromAccountUid),
      toAccountUid: t.toAccountUid!,
      fromAmount: fromAmount,
      fromCurrencyCode: fromCur,
      toAmount: toAmount,
      toCurrencyCode: toCur,
      date: t.date,
      comment: Value(t.comment),
      isRemoved: Value(t.isRemoved),
    );
  }

  Future<ImportResult> _summary(ImportPreview counts, Map<String, int> legacy) async {
    final s = await computeSummary(db);
    final mismatches = [
      for (final a in s.allAccounts)
        if (legacy.containsKey(a.uid) && legacy[a.uid] != s.allBalances[a.uid])
          BalanceMismatch(
            accountUid: a.uid,
            title: a.title,
            currencyCode: a.currencyCode,
            ours: s.allBalances[a.uid] ?? 0,
            legacy: legacy[a.uid]!,
          ),
    ];
    return ImportResult(
      counts: counts,
      balances: s.allBalances,
      totalInBase: s.totalInBase,
      missingRates: s.missingRates,
      mismatches: mismatches,
    );
  }
}
