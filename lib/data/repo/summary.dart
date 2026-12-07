import 'package:drift/drift.dart';

import '../../core/balance/balance.dart';
import '../db/app_database.dart';

class AccountsSummary {
  const AccountsSummary({
    required this.accounts,
    required this.allBalances,
    required this.allAccounts,
    required this.totalInBase,
    required this.baseCurrency,
    required this.missingRates,
  });

  /// Active (not removed, not archived) accounts with their balance in the
  /// account currency — what the Accounts screen lists.
  final List<(Account, int)> accounts;

  /// Balance of every non-removed account, archived included.
  final Map<String, int> allBalances;

  /// Every non-removed account, archived included.
  final List<Account> allAccounts;

  /// Sum of the listed accounts in [baseCurrency]. Archived accounts are not
  /// part of it, exactly as they are not part of the list.
  final int totalInBase;
  final String baseCurrency;

  /// Currencies with money but no rate into [baseCurrency]; left out of
  /// [totalInBase].
  final Set<String> missingRates;
}

/// The single place that turns the ledger into balances and the total.
Future<AccountsSummary> computeSummary(AppDatabase db) async {
  final base = (await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingleOrNull())
          ?.value ??
      'UAH';
  final all = await (db.select(db.accounts)
        ..where((a) => a.isRemoved.not())
        ..orderBy([(a) => OrderingTerm(expression: a.position), (a) => OrderingTerm(expression: a.title)]))
      .get();
  final txns = await (db.select(db.txns)..where((t) => t.isRemoved.not())).get();
  final transfers = await (db.select(db.transfers)..where((t) => t.isRemoved.not())).get();
  final rates = {
    for (final r in await (db.select(db.rates)..where((r) => r.toCode.equals(base))).get()) r.fromCode: r.value,
  };

  AccountRec rec(Account a) => AccountRec(uid: a.uid, currencyCode: a.currencyCode, ignoreInBalance: a.ignoreInBalance);
  final balances = accountBalances(
    [for (final a in all) rec(a)],
    [
      for (final t in txns)
        TxnRec(
          accountUid: t.accountUid,
          type: t.type,
          amountInAccountCurrency: t.amountInAccountCurrency,
          amountInDefaultCurrency: t.amountInDefaultCurrency,
          categoryUid: t.categoryUid,
          date: t.date,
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
        ),
    ],
  );

  final active = all.where((a) => !a.isArchived).toList();
  final missing = <String>{};
  final total = totalInBase(balances, [for (final a in active) rec(a)], base, (c) => rates[c], missingRates: missing);
  return AccountsSummary(
    accounts: [for (final a in active) (a, balances[a.uid] ?? 0)],
    allBalances: balances,
    allAccounts: all,
    totalInBase: total,
    baseCurrency: base,
    missingRates: missing,
  );
}
