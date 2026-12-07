import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/accounts_repo.dart';
import 'package:obr_budget/data/repo/ledger_repo.dart';

const draft = AccountDraft(
  title: 'Головний',
  icon: 'money',
  color: 0xFF9BB38C,
  currencyCode: 'UAH',
);

void main() {
  late AppDatabase db;
  var now = DateTime.utc(2026, 12, 7, 10);
  DateTime clock() => now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 7, 10);
  });
  tearDown(() => db.close());

  group('AccountsRepo', () {
    test('create stamps created and modified with a new uuid', () async {
      final repo = AccountsRepo(db, clock: clock);
      final uid = await repo.create(draft);
      expect(uid.length, 36);
      final a = (await repo.all()).single;
      expect(a.created, '2026-12-07T10:00:00.000Z');
      expect(a.modified, '2026-12-07T10:00:00.000Z');
      expect(a.title, 'Головний');
    });

    test('update changes fields and bumps modified only', () async {
      final repo = AccountsRepo(db, clock: clock);
      final uid = await repo.create(draft);
      now = DateTime.utc(2026, 12, 8, 9);
      await repo.update(uid, draft.copyWith(title: 'Картка'));
      final a = (await repo.all()).single;
      expect(a.title, 'Картка');
      expect(a.created, '2026-12-07T10:00:00.000Z');
      expect(a.modified, '2026-12-08T09:00:00.000Z');
    });

    test('remove is soft and hides from active list', () async {
      final repo = AccountsRepo(db, clock: clock);
      final keep = await repo.create(draft);
      final gone = await repo.create(draft.copyWith(title: 'Старий'));
      now = DateTime.utc(2026, 12, 9);
      await repo.remove(gone);

      final all = await repo.all(includeRemoved: true);
      final removed = all.firstWhere((a) => a.uid == gone);
      expect(removed.isRemoved, isTrue);
      expect(removed.modified, '2026-12-09T00:00:00.000Z');
      expect(await repo.all(), hasLength(1));

      final active = await repo.watchActive().first;
      expect(active.map((a) => a.uid), [keep]);
    });

    test('watchActive hides archived and orders by position then title', () async {
      final repo = AccountsRepo(db, clock: clock);
      await repo.create(draft.copyWith(title: 'Б', position: 1));
      await repo.create(draft.copyWith(title: 'А', position: 1));
      await repo.create(draft.copyWith(title: 'В', position: 0));
      await repo.create(draft.copyWith(title: 'Архів', isArchived: true));
      final active = await repo.watchActive().first;
      expect(active.map((a) => a.title), ['В', 'А', 'Б']);
    });
  });

  group('LedgerRepo', () {
    Future<void> txn(String uid, String date, {bool removed = false}) =>
        db.into(db.txns).insert(TxnsCompanion.insert(
              uid: uid,
              created: 'c',
              modified: 'm',
              type: 'Expense',
              accountUid: 'a1',
              date: date,
              amountInAccountCurrency: 100,
              accountCurrencyCode: 'UAH',
              amountInDefaultCurrency: 100,
              isRemoved: Value(removed),
            ));

    test('txnsBetween is inclusive and excludes removed', () async {
      await txn('in1', '2026-12-01');
      await txn('in2', '2026-12-07');
      await txn('out', '2026-11-30');
      await txn('out2', '2026-12-08');
      await txn('rm', '2026-12-03', removed: true);
      final list = await LedgerRepo(db, clock: clock).txnsBetween('2026-12-01', '2026-12-07');
      expect(list.map((t) => t.uid).toSet(), {'in1', 'in2'});
    });

    test('upsertRate inserts then overwrites; ratesTo maps by source code', () async {
      final repo = LedgerRepo(db, clock: clock);
      await repo.upsertRate('USD', 'UAH', 44.5, 'import');
      await repo.upsertRate('USD', 'UAH', 45.0, 'api');
      await repo.upsertRate('ct:BTC', 'UAH', 3485608, 'import');
      await repo.upsertRate('UAH', 'USD', 0.022, 'import');
      expect(await repo.ratesTo('UAH'), {'USD': 45.0, 'ct:BTC': 3485608.0});
    });
  });
}
