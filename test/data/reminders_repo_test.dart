import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/schedule/schedule.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/reminders_repo.dart';
import 'package:obr_budget/data/repo/txn_repo.dart';

import '../support/seed.dart';

ReminderDraft payment({
  String title = 'Оренда',
  String start = '2026-10-15',
  String currency = 'UAH',
  bool auto = true,
  bool enabled = true,
  String kind = 'regularPayment',
}) =>
    ReminderDraft(
      kind: kind,
      title: title,
      type: 'Expense',
      accountUid: 'card',
      categoryUid: 'cafe',
      amount: 30000,
      currencyCode: currency,
      frequency: Frequency.month,
      startDate: start,
      time: '09:00',
      addAutomatically: auto,
      enabled: enabled,
    );

void main() {
  late AppDatabase db;
  late RemindersRepo repo;
  late TxnRepo txns;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = RemindersRepo(db, clock: () => DateTime.utc(2026, 12, 1));
    txns = TxnRepo(db, clock: () => DateTime.utc(2026, 12, 1));
    await seedAccount(db, 'card', 'UAH');
    await seedCategory(db, 'cafe', 'Expense');
  });
  tearDown(() => db.close());

  Future<List<Txn>> booked() => (db.select(db.txns)..orderBy([(t) => OrderingTerm(expression: t.date)])).get();

  test('books every missed occurrence once, idempotently', () async {
    final uid = await repo.create(payment());
    expect(await autoAddDue(db, txns, today: '2026-12-14'), 2);
    final rows = await booked();
    expect(rows.map((t) => t.date), ['2026-10-15', '2026-11-15']);
    expect(rows.first.amountInAccountCurrency, 30000);
    expect(rows.first.comment, 'Оренда');
    expect((await repo.byUid(uid))!.lastAddedDate, '2026-12-14');

    expect(await autoAddDue(db, txns, today: '2026-12-14'), 0);
    expect(await autoAddDue(db, txns, today: '2026-12-15'), 1);
    expect((await booked()).length, 3);
  });

  test('disabled, manual, removed and plain reminders are not booked', () async {
    await repo.create(payment(enabled: false));
    await repo.create(payment(auto: false));
    await repo.create(payment(kind: 'reminding'));
    final gone = await repo.create(payment());
    await repo.remove(gone);
    expect(await autoAddDue(db, txns, today: '2026-12-14'), 0);
    expect(await booked(), isEmpty);
  });

  test('setEnabled switches booking on', () async {
    final uid = await repo.create(payment(enabled: false));
    await repo.setEnabled(uid, true);
    expect(await autoAddDue(db, txns, today: '2026-12-14'), 2);
  });

  test('a failing reminder keeps its lastAddedDate, others still book', () async {
    final bad = await repo.create(payment(title: 'Долари', currency: 'USD'));
    final good = await repo.create(payment());
    expect(await autoAddDue(db, txns, today: '2026-12-14'), 2);
    expect((await repo.byUid(bad))!.lastAddedDate, isNull);
    expect((await repo.byUid(good))!.lastAddedDate, '2026-12-14');
    expect((await booked()).map((t) => t.comment), ['Оренда', 'Оренда']);

    await seedRate(db, 'USD', 'UAH', 40);
    expect(await autoAddDue(db, txns, today: '2026-12-14'), 2);
    expect((await repo.byUid(bad))!.lastAddedDate, '2026-12-14');
  });

  test('watchAll orders by next occurrence and hides removed', () async {
    final late = await repo.create(payment(title: 'Пізно', start: '2026-12-28'));
    await repo.create(payment(title: 'Рано', start: '2026-12-03'));
    final gone = await repo.create(payment(title: 'Видалено'));
    await repo.remove(gone);
    final list = await repo.watchAll(today: '2026-12-01').first;
    expect(list.map((r) => r.title), ['Рано', 'Пізно']);
    expect(list.last.uid, late);
  });

  test('update changes fields', () async {
    final uid = await repo.create(payment());
    await repo.update(uid, payment(title: 'Інтернет'));
    expect((await repo.byUid(uid))!.title, 'Інтернет');
  });

  test('concurrent runs never double-book', () async {
    await repo.create(payment());
    final r = await Future.wait([
      autoAddDue(db, txns, today: '2026-12-14'),
      autoAddDue(db, txns, today: '2026-12-14'),
    ]);
    expect(r.reduce((a, b) => a + b), 2);
    expect((await booked()).length, 2);
  });

  test('a corrupt period isolates to its reminder', () async {
    final bad = await repo.create(payment(title: 'Зламано'));
    await (db.update(db.reminders)..where((x) => x.uid.equals(bad)))
        .write(const RemindersCompanion(period: Value('Bogus')));
    final good = await repo.create(payment());
    expect(await autoAddDue(db, txns, today: '2026-12-14'), 2);
    expect((await repo.byUid(good))!.lastAddedDate, '2026-12-14');
    final list = await repo.watchAll(today: '2026-12-01').first;
    expect(list.map((r) => r.title), ['Оренда', 'Зламано']);
  });

  test('auto-added payments get the same uid and stamp on every phone', () async {
    final uid = await repo.create(payment());
    await autoAddDue(db, txns, today: '2026-10-15');
    final t = (await db.select(db.txns).get()).single;
    expect(t.uid, autoTxnUid(uid, '2026-10-15'));
    expect(t.modified, '2026-10-15T00:00:00.000Z');
    expect(t.created, '2026-10-15T00:00:00.000Z');
    expect(autoTxnUid(uid, '2026-10-15'), autoTxnUid(uid, '2026-10-15'));
    expect(autoTxnUid(uid, '2026-10-15'), isNot(autoTxnUid(uid, '2026-11-15')));
  });

  test('a deleted auto-added payment is never booked again', () async {
    final uid = await repo.create(payment());
    await autoAddDue(db, txns, today: '2026-10-15');
    await db.customStatement('update txns set is_removed = 1');
    await db.customStatement('update reminders set last_added_date = null');
    expect(await autoAddDue(db, txns, today: '2026-10-15'), 0);
    final rows = await db.select(db.txns).get();
    expect(rows, hasLength(1));
    expect(rows.single.isRemoved, isTrue);
    expect((await repo.byUid(uid))!.lastAddedDate, '2026-10-15');
  });
}
