import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/schedule/schedule.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/reminders_repo.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';
import 'package:obr_budget/data/sync/synced_tables.dart';

import '../support/seed.dart';

Future<List<Map<String, Object?>>> raw(AppDatabase db, String table) async =>
    [for (final r in await db.customSelect('select * from $table order by uid').get()) r.data];

void main() {
  late AppDatabase a, b;

  setUp(() async {
    a = AppDatabase(NativeDatabase.memory());
    b = AppDatabase(NativeDatabase.memory());
    await seedHomeData(a);
    await seedTransfer(a, 'tr', 'card', 'usd', 445000, 'UAH', 10000, 'USD', '2026-12-03');
    await RemindersRepo(a).create(const ReminderDraft(
        kind: 'regularPayment', title: 'Оренда', type: 'Expense', frequency: Frequency.month,
        startDate: '2026-12-15', time: '20:00', addAutomatically: true, accountUid: 'card', amount: 30000, currencyCode: 'UAH'));
    await a.customStatement("update categories set use_count = 7, last_use = '2026-12-07'");
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });

  test('synced tables in apply order', () {
    expect(syncedTables.map((t) => t.name), ['accounts', 'categories', 'reminders', 'txns', 'transfers']);
  });

  test('every synced table round-trips through the plain codec', () async {
    const codec = PlainCodec();
    expect(codec.enc, 0);
    for (final t in syncedTables) {
      for (final row in await t.pending(a)) {
        final doc = CloudDoc(
            table: t.name, uid: row['uid']! as String, modified: row['modified']! as String,
            isRemoved: row['is_removed'] == 1, enc: codec.enc, data: codec.encode(row, table: t.name, uid: row['uid']! as String, modified: row['modified']! as String), device: 'a');
        await t.apply(b, codec.decode(doc));
      }
    }
    for (final t in ['accounts', 'txns', 'transfers', 'reminders']) {
      expect(await raw(b, t), await raw(a, t), reason: t);
    }
    final cats = await raw(b, 'categories');
    expect(cats.map((c) => c['title']), (await raw(a, 'categories')).map((c) => c['title']));
    expect(cats.every((c) => c['use_count'] == 0 && c['last_use'] == null), isTrue,
        reason: 'usage counters never travel');
  });

  test('applying keeps the local usage counters of an existing category', () async {
    await seedCategory(b, 'cafe', 'Expense', title: 'Старе');
    await b.customStatement("update categories set use_count = 3, last_use = '2026-11-01'");
    final row = (await synced('categories').pending(a)).firstWhere((r) => r['uid'] == 'cafe');
    await synced('categories').apply(b, row);
    final c = (await raw(b, 'categories')).single;
    expect(c['title'], 'Кафе');
    expect(c['use_count'], 3);
    expect(c['last_use'], '2026-11-01');
  });

  test('pending lists rows the cloud does not hold at their current stamp', () async {
    final accounts = synced('accounts');
    expect((await accounts.pending(a)).map((r) => r['uid']), unorderedEquals(['card', 'usd']));
    await markSynced(a, 'accounts', 'card', '2026-12-01T10:00:00.000Z');
    expect((await accounts.pending(a)).map((r) => r['uid']), ['usd']);
    await a.customStatement("update accounts set modified = '2026-12-09T00:00:00.000Z' where uid = 'card'");
    expect((await accounts.pending(a)).map((r) => r['uid']), unorderedEquals(['card', 'usd']));
    expect((await accounts.local(a, 'card'))!['modified'], '2026-12-09T00:00:00.000Z');
    expect(await accounts.local(a, 'nope'), isNull);
  });
}
