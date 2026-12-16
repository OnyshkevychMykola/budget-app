import 'package:drift/drift.dart';

/// Columns every synced entity carries (spec §5.3): a stable UUID, UTC
/// ISO-8601 timestamps and a soft-delete flag.
mixin SyncColumns on Table {
  TextColumn get uid => text()();
  TextColumn get created => text()();
  TextColumn get modified => text()();
  BoolColumn get isRemoved => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {uid};
}

@DataClassName('Account')
class Accounts extends Table with SyncColumns {
  TextColumn get title => text()();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
  TextColumn get currencyCode => text()();
  BoolColumn get ignoreInBalance => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get comment => text().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();
}

@DataClassName('Category')
class Categories extends Table with SyncColumns {
  /// `Expense` or `Income`.
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
  IntColumn get limitAmount => integer().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  IntColumn get useCount => integer().withDefault(const Constant(0))();
  TextColumn get lastUse => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

@DataClassName('Txn')
@TableIndex(name: 'txns_date', columns: {#date})
@TableIndex(name: 'txns_account', columns: {#accountUid})
class Txns extends Table with SyncColumns {
  /// `Expense` or `Income`.
  TextColumn get type => text()();
  TextColumn get accountUid => text()();
  TextColumn get categoryUid => text().nullable()();

  /// Local calendar date `YYYY-MM-DD`.
  TextColumn get date => text()();
  IntColumn get amountInAccountCurrency => integer()();
  TextColumn get accountCurrencyCode => text()();
  IntColumn get amountInRealCurrency => integer().nullable()();
  TextColumn get realCurrencyCode => text().nullable()();
  IntColumn get amountInDefaultCurrency => integer()();
  TextColumn get comment => text().withDefault(const Constant(''))();
}

@DataClassName('Transfer')
@TableIndex(name: 'transfers_date', columns: {#date})
class Transfers extends Table with SyncColumns {
  /// Null means an opening balance of [toAccountUid].
  TextColumn get fromAccountUid => text().nullable()();
  TextColumn get toAccountUid => text()();
  IntColumn get fromAmount => integer()();
  TextColumn get fromCurrencyCode => text()();
  IntColumn get toAmount => integer()();
  TextColumn get toCurrencyCode => text()();
  TextColumn get date => text()();
  TextColumn get comment => text().withDefault(const Constant(''))();
}

@DataClassName('Rate')
class Rates extends Table {
  TextColumn get fromCode => text()();
  TextColumn get toCode => text()();
  RealColumn get value => real()();
  TextColumn get modified => text()();

  /// `api`, `manual` or `import`.
  TextColumn get source => text()();

  @override
  Set<Column> get primaryKey => {fromCode, toCode};
}

@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Reminders and regular payments (one table, told apart by [kind]).
@DataClassName('Reminder')
class Reminders extends Table with SyncColumns {
  /// `reminding` or `regularPayment`.
  TextColumn get kind => text()();
  TextColumn get title => text()();

  /// `Expense` or `Income`.
  TextColumn get type => text()();
  TextColumn get accountUid => text().nullable()();
  TextColumn get categoryUid => text().nullable()();

  /// Minor units of [currencyCode].
  IntColumn get amount => integer().nullable()();
  TextColumn get currencyCode => text().nullable()();

  /// `Once`, `Day`, `Week`, `Month`, `Quarter` or `Year`.
  TextColumn get period => text()();

  /// Local calendar date `YYYY-MM-DD`.
  TextColumn get startDate => text()();

  /// Local time `HH:mm`.
  TextColumn get time => text()();
  TextColumn get endDate => text().nullable()();
  BoolColumn get addAutomatically => boolean()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get lastAddedDate => text().nullable()();
  TextColumn get comment => text().withDefault(const Constant(''))();
}

/// What the cloud holds for each synced row: the `modified` stamp last pushed
/// or pulled. A row whose own `modified` differs is waiting to be pushed.
@DataClassName('CloudRow')
class CloudRows extends Table {
  TextColumn get tableName_ => text().named('table_name')();
  TextColumn get uid => text()();
  TextColumn get modified => text()();

  @override
  Set<Column> get primaryKey => {tableName_, uid};
}
