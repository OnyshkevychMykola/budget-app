/// Rows of the old app's backup, with `sync_link` relations resolved.
/// Field names follow the legacy columns.
library;

const _keep = Object();

class LegacyBackupException implements Exception {
  const LegacyBackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

class LegacyAccount {
  const LegacyAccount({
    required this.uid,
    required this.created,
    required this.modified,
    required this.title,
    required this.icon,
    required this.color,
    required this.currencyCode,
    this.ignoreInBalance = false,
    this.isActive = true,
    this.isRemoved = false,
    this.isArchived = false,
    this.position = 0,
    this.comment,
  });

  final String uid, created, modified, title, icon, currencyCode;
  final int color, position;
  final bool ignoreInBalance, isActive, isRemoved, isArchived;
  final String? comment;
}

class LegacyCategory {
  const LegacyCategory({
    required this.uid,
    required this.created,
    required this.modified,
    required this.title,
    required this.type,
    required this.icon,
    required this.color,
    this.useCount = 0,
    this.lastUse,
    this.isRemoved = false,
    this.limitAmount,
    this.position = 0,
    this.isArchived = false,
  });

  final String uid, created, modified, title, type, icon;
  final int color, useCount, position;
  final String? lastUse;
  final bool isRemoved, isArchived;
  final int? limitAmount;
}

class LegacyTxn {
  const LegacyTxn({
    required this.uid,
    required this.created,
    required this.modified,
    required this.type,
    required this.date,
    this.amountInDefaultCurrency,
    this.amountInRealCurrency,
    this.realCurrencyCode,
    this.amountInAccountCurrency,
    this.accountCurrencyCode,
    this.comment = '',
    this.isRemoved = false,
    this.accountUid,
    this.categoryUid,
  });

  final String uid, created, modified, type, date, comment;
  final int? amountInDefaultCurrency, amountInRealCurrency, amountInAccountCurrency;
  final String? realCurrencyCode, accountCurrencyCode, accountUid, categoryUid;
  final bool isRemoved;

  /// Pass `null` explicitly to clear a nullable field.
  LegacyTxn copyWith({
    String? uid,
    Object? amountInRealCurrency = _keep,
    Object? realCurrencyCode = _keep,
    Object? amountInAccountCurrency = _keep,
    Object? accountCurrencyCode = _keep,
    Object? accountUid = _keep,
    Object? categoryUid = _keep,
    bool? isRemoved,
  }) =>
      LegacyTxn(
        uid: uid ?? this.uid,
        created: created,
        modified: modified,
        type: type,
        date: date,
        amountInDefaultCurrency: amountInDefaultCurrency,
        amountInRealCurrency:
            identical(amountInRealCurrency, _keep) ? this.amountInRealCurrency : amountInRealCurrency as int?,
        realCurrencyCode: identical(realCurrencyCode, _keep) ? this.realCurrencyCode : realCurrencyCode as String?,
        amountInAccountCurrency: identical(amountInAccountCurrency, _keep)
            ? this.amountInAccountCurrency
            : amountInAccountCurrency as int?,
        accountCurrencyCode:
            identical(accountCurrencyCode, _keep) ? this.accountCurrencyCode : accountCurrencyCode as String?,
        comment: comment,
        isRemoved: isRemoved ?? this.isRemoved,
        accountUid: identical(accountUid, _keep) ? this.accountUid : accountUid as String?,
        categoryUid: identical(categoryUid, _keep) ? this.categoryUid : categoryUid as String?,
      );
}

class LegacyTransfer {
  const LegacyTransfer({
    required this.uid,
    required this.created,
    required this.modified,
    this.fromAmount,
    this.fromCurrencyCode,
    this.toAmount,
    this.toCurrencyCode,
    required this.date,
    this.comment = '',
    this.isRemoved = false,
    this.fromAccountUid,
    this.toAccountUid,
  });

  /// Same-currency transfers in the old app store only the sender side:
  /// [toAmount] and [toCurrencyCode] are then null (resolved by the importer).
  final String uid, created, modified, date, comment;
  final String? fromCurrencyCode, toCurrencyCode;
  final int? fromAmount, toAmount;
  final bool isRemoved;
  final String? fromAccountUid, toAccountUid;
}

class LegacyRate {
  const LegacyRate({required this.from, required this.to, required this.value});
  final String from, to;
  final double value;
}

class LegacyBackup {
  const LegacyBackup({
    required this.accounts,
    required this.categories,
    required this.txns,
    required this.transfers,
    required this.rates,
    required this.defaultCurrency,
    this.legacyBalances = const {},
  });

  final List<LegacyAccount> accounts;
  final List<LegacyCategory> categories;
  final List<LegacyTxn> txns;
  final List<LegacyTransfer> transfers;
  final List<LegacyRate> rates;
  final String defaultCurrency;

  /// The old app's cached balance per account uid (table `account_balance`),
  /// in the account currency's minor units. Empty when the table is absent.
  final Map<String, int> legacyBalances;

  /// Copy with [t] appended to [txns].
  LegacyBackup copyWithTxn(LegacyTxn t) => LegacyBackup(
        accounts: accounts,
        categories: categories,
        txns: [...txns, t],
        transfers: transfers,
        rates: rates,
        defaultCurrency: defaultCurrency,
        legacyBalances: legacyBalances,
      );
}
