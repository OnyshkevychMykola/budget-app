import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/balance/balance.dart';
import 'data/db/app_database.dart';
import 'data/repo/accounts_repo.dart';
import 'data/repo/ledger_repo.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.openFile();
  ref.onDispose(db.close);
  return db;
});

final accountsRepoProvider = Provider((ref) => AccountsRepo(ref.watch(databaseProvider)));
final ledgerRepoProvider = Provider((ref) => LedgerRepo(ref.watch(databaseProvider)));

class AccountsSummary {
  const AccountsSummary({required this.accounts, required this.totalInBase, required this.baseCurrency});

  /// Active accounts with their balance in the account currency.
  final List<(Account, int)> accounts;
  final int totalInBase;
  final String baseCurrency;
}

/// Recomputes whenever accounts, transactions, transfers or rates change.
final balancesProvider = StreamProvider<AccountsSummary>((ref) {
  final db = ref.watch(databaseProvider);
  final ledger = ref.watch(ledgerRepoProvider);
  final trigger = db.customSelect('select 1',
      readsFrom: {db.accounts, db.txns, db.transfers, db.rates, db.settings}).watch();

  return trigger.asyncMap((_) async {
    final base = (await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingleOrNull())
            ?.value ??
        'UAH';
    final accounts = await (db.select(db.accounts)
          ..where((a) => a.isRemoved.not() & a.isArchived.not())
          ..orderBy([(a) => OrderingTerm(expression: a.position), (a) => OrderingTerm(expression: a.title)]))
        .get();
    final recs = [
      for (final a in accounts) AccountRec(uid: a.uid, currencyCode: a.currencyCode, ignoreInBalance: a.ignoreInBalance),
    ];
    final balances = accountBalances(
      recs,
      [
        for (final t in await ledger.txnsAll())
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
        for (final t in await ledger.transfersAll())
          TransferRec(
            fromAccountUid: t.fromAccountUid,
            toAccountUid: t.toAccountUid,
            fromAmount: t.fromAmount,
            toAmount: t.toAmount,
            date: t.date,
          ),
      ],
    );
    final rates = await ledger.ratesTo(base);
    return AccountsSummary(
      accounts: [for (final a in accounts) (a, balances[a.uid] ?? 0)],
      totalInBase: totalInBase(balances, recs, base, (c) => rates[c] ?? 0),
      baseCurrency: base,
    );
  });
});
