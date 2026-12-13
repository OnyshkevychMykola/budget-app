import 'package:drift/drift.dart';
import 'package:obr_budget/data/db/app_database.dart';

const t0 = '2026-12-01T10:00:00.000Z';

Future<void> seedAccount(AppDatabase db, String uid, String currency, {String? title, bool archived = false}) =>
    db.into(db.accounts).insert(AccountsCompanion.insert(
          uid: uid,
          created: t0,
          modified: t0,
          title: title ?? uid,
          icon: 'money',
          color: 0xFF9BB38C,
          currencyCode: currency,
          isArchived: Value(archived),
        ));

Future<void> seedCategory(AppDatabase db, String uid, String type,
        {String? title, String? lastUse, bool archived = false, bool removed = false, int position = 0}) =>
    db.into(db.categories).insert(CategoriesCompanion.insert(
          uid: uid,
          created: t0,
          modified: t0,
          type: type,
          title: title ?? uid,
          icon: 'question',
          color: 0xFF8A8A8A,
          lastUse: Value(lastUse),
          isArchived: Value(archived),
          isRemoved: Value(removed),
          position: Value(position),
        ));

Future<void> seedRate(AppDatabase db, String from, String to, double value) => db
    .into(db.rates)
    .insert(RatesCompanion.insert(fromCode: from, toCode: to, value: value, modified: t0, source: 'manual'));

Future<void> seedTxn(AppDatabase db, String uid, String type, String account, String? cat, String date, int base,
        {int? inAccount, String cur = 'UAH', String comment = ''}) =>
    db.into(db.txns).insert(TxnsCompanion.insert(
          uid: uid,
          created: t0,
          modified: t0,
          type: type,
          accountUid: account,
          categoryUid: Value(cat),
          date: date,
          amountInAccountCurrency: inAccount ?? base,
          accountCurrencyCode: cur,
          amountInDefaultCurrency: base,
          comment: Value(comment),
        ));

/// The home-screen data set shared by data and widget tests (anchor 2026-12-07).
Future<void> seedHomeData(AppDatabase db) async {
  await seedAccount(db, 'card', 'UAH', title: 'Картка');
  await seedAccount(db, 'usd', 'USD', title: 'Долари');
  await seedCategory(db, 'cafe', 'Expense', title: 'Кафе');
  await seedCategory(db, 'house', 'Expense', title: 'Дім');
  await seedCategory(db, 'sal', 'Income', title: 'Зарплата');
  await seedTxn(db, 'a', 'Expense', 'card', 'cafe', '2026-12-06', 18000);
  await seedTxn(db, 'b', 'Expense', 'card', 'cafe', '2026-12-07', 22000, comment: 'обід');
  await seedTxn(db, 'c', 'Expense', 'card', 'house', '2026-12-05', 120000);
  await seedTxn(db, 'd', 'Income', 'card', 'sal', '2026-12-01', 2500000);
  await seedTxn(db, 'e', 'Expense', 'usd', 'cafe', '2026-11-20', 44500, inAccount: 1000, cur: 'USD');
}

Future<void> seedTransfer(AppDatabase db, String uid, String? from, String to, int fromAmount, String fromCur,
        int toAmount, String toCur, String date) =>
    db.into(db.transfers).insert(TransfersCompanion.insert(
          uid: uid,
          created: t0,
          modified: t0,
          fromAccountUid: Value(from),
          toAccountUid: to,
          fromAmount: fromAmount,
          fromCurrencyCode: fromCur,
          toAmount: toAmount,
          toCurrencyCode: toCur,
          date: date,
        ));

