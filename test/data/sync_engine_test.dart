import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/schedule/schedule.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/reminders_repo.dart';
import 'package:obr_budget/data/repo/txn_repo.dart';
import 'package:obr_budget/data/sync/crypto_codec.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';
import 'package:obr_budget/data/sync/sync_engine.dart';

import '../support/fake_cloud.dart';
import '../support/seed.dart';

Future<List<Map<String, Object?>>> rows(AppDatabase db, String table) async =>
    [for (final r in await db.customSelect('select * from $table order by uid').get()) r.data];

Future<void> stampTxn(AppDatabase db, String uid, String set, String modified) =>
    db.customStatement("update txns set $set, modified = '$modified' where uid = '$uid'");

void main() {
  late FakeCloudStore cloud;
  late AppDatabase a, b;
  late SyncEngine ea, eb;

  SyncEngine engine(AppDatabase db, String device, {String household = 'h1'}) =>
      SyncEngine(db, cloud, const PlainCodec(), device: device, householdId: household);

  setUp(() async {
    cloud = FakeCloudStore();
    a = AppDatabase(NativeDatabase.memory());
    b = AppDatabase(NativeDatabase.memory());
    ea = engine(a, 'a');
    eb = engine(b, 'b');
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });

  /// A owns data and uploads it; B starts empty and downloads it.
  Future<void> bothSignedIn() async {
    await seedHomeData(a);
    expect(await ea.inspect(), FirstSignIn.upload);
    await ea.start(FirstSignInChoice.merge);
    expect(await eb.inspect(), FirstSignIn.download);
    await eb.start(FirstSignInChoice.merge);
  }

  test('rows, edits and deletions travel both ways', () async {
    await bothSignedIn();
    expect(await rows(b, 'txns'), await rows(a, 'txns'));
    expect(await rows(b, 'accounts'), await rows(a, 'accounts'));

    await stampTxn(b, 'b', "comment = 'вечеря'", '2026-12-08T10:00:00.000Z');
    await eb.sync();
    await ea.sync();
    expect((await rows(a, 'txns')).firstWhere((r) => r['uid'] == 'b')['comment'], 'вечеря');

    await stampTxn(a, 'b', 'is_removed = 1', '2026-12-08T11:00:00.000Z');
    await ea.sync();
    await eb.sync();
    expect((await rows(b, 'txns')).firstWhere((r) => r['uid'] == 'b')['is_removed'], 1);
  });

  for (final aFirst in [true, false]) {
    test('offline edits of one row: the newer wins (${aFirst ? 'A' : 'B'} syncs first)', () async {
      await bothSignedIn();
      await stampTxn(a, 'a', "comment = 'від A'", '2026-12-08T10:00:00.000Z');
      await stampTxn(b, 'a', "comment = 'від B'", '2026-12-08T10:05:00.000Z');
      final order = aFirst ? [ea, eb, ea] : [eb, ea, eb, ea];
      for (final e in order) {
        await e.sync();
      }
      for (final db in [a, b]) {
        expect((await rows(db, 'txns')).firstWhere((r) => r['uid'] == 'a')['comment'], 'від B');
      }
    });
  }

  test('a category rename survives the other phone using the category', () async {
    await bothSignedIn();
    await a.customStatement("update categories set title = 'Ресторани', modified = '2026-12-08T10:00:00.000Z' where uid = 'cafe'");
    await TxnRepo(b, clock: () => DateTime.utc(2026, 12, 9))
        .create(const TxnDraft(type: 'Expense', accountUid: 'card', categoryUid: 'cafe', date: '2026-12-09', amount: 100, currencyCode: 'UAH'));
    await eb.sync();
    await ea.sync();
    await eb.sync();
    for (final db in [a, b]) {
      expect((await rows(db, 'categories')).firstWhere((r) => r['uid'] == 'cafe')['title'], 'Ресторани');
    }
  });

  test('both phones auto-adding a payment make one row; a deletion is never undone', () async {
    await bothSignedIn();
    final uid = await RemindersRepo(a).create(const ReminderDraft(
        kind: 'regularPayment', title: 'Оренда', type: 'Expense', frequency: Frequency.month,
        startDate: '2026-12-10', time: '20:00', addAutomatically: true, accountUid: 'card', amount: 30000, currencyCode: 'UAH'));
    await ea.sync();
    await eb.sync();
    await autoAddDue(a, TxnRepo(a), today: '2026-12-10');
    await autoAddDue(b, TxnRepo(b), today: '2026-12-10');
    await ea.sync();
    await eb.sync();
    final id = autoTxnUid(uid, '2026-12-10');
    expect(cloud.docs.where((d) => d.uid == id), hasLength(1));

    await stampTxn(a, id, 'is_removed = 1', '2026-12-10T12:00:00.000Z');
    await ea.sync();
    // B never saw the deletion and books the month again.
    await b.customStatement('update reminders set last_added_date = null');
    await b.customStatement("delete from txns where uid = '$id'");
    await autoAddDue(b, TxnRepo(b), today: '2026-12-10');
    await eb.sync();
    await ea.sync();
    for (final db in [a, b]) {
      expect((await rows(db, 'txns')).firstWhere((r) => r['uid'] == id)['is_removed'], 1);
    }
  });

  test('an idle sync writes nothing and pulled rows are not pushed back', () async {
    await seedHomeData(a);
    await ea.start(FirstSignInChoice.merge);
    final afterUpload = cloud.putCalls;
    await eb.start(FirstSignInChoice.merge);
    expect(cloud.putCalls, afterUpload, reason: 'downloading must not echo rows back');
    final calls = cloud.putCalls;
    await ea.sync();
    await eb.sync();
    expect(cloud.putCalls, calls);
  });

  test('a big first upload goes in batches and resumes after a failure', () async {
    await seedAccount(a, 'card', 'UAH');
    for (var i = 0; i < 1200; i++) {
      await seedTxn(a, 't$i', 'Expense', 'card', null, '2026-12-01', 100);
    }
    expect(await ea.inspect(), FirstSignIn.upload);
    cloud.failNextPutAfter = 1;
    await expectLater(ea.start(FirstSignInChoice.merge), throwsA(isA<CloudException>()));
    expect(cloud.docs.length, 500);
    await ea.sync();
    expect(cloud.docs.length, 1201);
    expect(cloud.putCalls, 4, reason: '500 ok, failed, then 500 + 201');
  });

  test('rows committed together are all pulled even when a page ends mid-commit', () async {
    await seedAccount(a, 'card', 'UAH');
    for (var i = 0; i < 299; i++) {
      await seedTxn(a, 'x$i', 'Expense', 'card', null, '2026-12-01', 100);
    }
    await ea.start(FirstSignInChoice.merge); // commit 1: 300 docs
    for (var i = 0; i < 500; i++) {
      await seedTxn(a, 'y$i', 'Expense', 'card', null, '2026-12-02', 100);
    }
    await ea.sync(); // commit 2: 500 docs sharing one server time
    await eb.start(FirstSignInChoice.merge);
    expect((await rows(b, 'txns')).length, 799);
  });

  test('sync refuses to run for a household this phone has not started', () async {
    await seedHomeData(a);
    await ea.start(FirstSignInChoice.merge);
    expect(() => engine(a, 'a', household: 'h2').sync(), throwsStateError);
  });

  test('a stale key is noticed before pushing even with nothing to pull', () async {
    final k1 = await deriveKey('пароль1', 'h1', memory: 64, iterations: 1);
    final k2 = await deriveKey('пароль2', 'h1', memory: 64, iterations: 1);
    await seedHomeData(a);
    await SyncEngine(a, cloud, CryptoCodec(k1), device: 'a', householdId: 'h1').start(FirstSignInChoice.merge);
    final stale = SyncEngine(b, cloud, CryptoCodec(k2), device: 'b', householdId: 'h1');
    await SyncEngine(b, cloud, CryptoCodec(k1), device: 'b', householdId: 'h1').start(FirstSignInChoice.merge);
    await b.customStatement("update accounts set title = 'з B', modified = '2026-12-09T00:00:00.000Z' where uid = 'card'");
    final calls = cloud.putCalls;
    expect((await stale.sync()).needsPassword, isTrue);
    expect(cloud.putCalls, calls);
  });

  test('re-upload forgets what the cloud held before clearing it', () async {
    await seedHomeData(a);
    await ea.start(FirstSignInChoice.merge);
    cloud.failNextClear = true;
    await expectLater(ea.reupload(), throwsA(isA<CloudException>()));
    expect(await a.select(a.cloudRows).get(), isEmpty, reason: 'a crash after clear must not leave rows marked synced');
  });

  test('first sign-in choices', () async {
    await seedHomeData(a);
    await ea.start(FirstSignInChoice.merge);
    await seedAccount(b, 'own', 'UAH', title: 'Свій');
    expect(await eb.inspect(), FirstSignIn.choose);

    await eb.start(FirstSignInChoice.merge);
    expect((await rows(b, 'accounts')).map((r) => r['uid']), unorderedEquals(['card', 'usd', 'own']));
    await ea.sync();
    expect((await rows(a, 'accounts')).map((r) => r['uid']), contains('own'));
    expect(await eb.inspect(), FirstSignIn.ready);
  });

  test('replace leaves exactly the cloud rows', () async {
    await seedHomeData(a);
    await ea.start(FirstSignInChoice.merge);
    await seedAccount(b, 'own', 'UAH');
    await eb.start(FirstSignInChoice.replace);
    expect((await rows(b, 'accounts')).map((r) => r['uid']), unorderedEquals(['card', 'usd']));
    expect(cloud.docs.where((d) => d.uid == 'own'), isEmpty);
  });

  test('another household with local data only offers replace', () async {
    await seedHomeData(a);
    await ea.start(FirstSignInChoice.merge);
    final other = engine(a, 'a', household: 'h2');
    expect(await other.inspect(), FirstSignIn.replaceOnly);
    expect(() => other.start(FirstSignInChoice.merge), throwsStateError);
  });

  group('encryption', () {
    late List<int> k1, k2;
    setUpAll(() async {
      k1 = await deriveKey('пароль1', 'h1', memory: 64, iterations: 1);
      k2 = await deriveKey('пароль2', 'h1', memory: 64, iterations: 1);
    });
    SyncEngine crypt(AppDatabase db, String device, List<int> key) =>
        SyncEngine(db, cloud, CryptoCodec(key), device: device, householdId: 'h1');

    test('step-1 plaintext docs are re-encrypted once; the other phone reads them', () async {
      await seedHomeData(a);
      await ea.start(FirstSignInChoice.merge);
      expect(cloud.docs.every((d) => d.enc == 0), isTrue);
      await crypt(a, 'a', k1).sync();
      expect(cloud.docs.every((d) => d.enc == 1), isTrue);
      expect(cloud.docs.any((d) => d.data.contains('Картка')), isFalse);
      final calls = cloud.putCalls;
      await crypt(a, 'a', k1).sync();
      expect(cloud.putCalls, calls, reason: 'migration happens once');
      await crypt(b, 'b', k1).start(FirstSignInChoice.merge);
      expect(await rows(b, 'accounts'), await rows(a, 'accounts'));
    });

    test('a stale key asks for the password and changes nothing', () async {
      await seedHomeData(a);
      await crypt(a, 'a', k1).start(FirstSignInChoice.merge);
      await seedAccount(b, 'own', 'UAH');
      final eStale = crypt(b, 'b', k2);
      final r = await eStale.start(FirstSignInChoice.merge);
      expect(r.needsPassword, isTrue);
      expect((await rows(b, 'accounts')).map((x) => x['uid']), ['own']);
      expect(cloud.docs.where((d) => d.uid == 'own'), isEmpty, reason: 'nothing pushed with the wrong key');
      final plain = await engine(b, 'b').sync();
      expect(plain.needsPassword, isTrue, reason: 'no key at all');
    });

    test('a stale key is noticed even when every cloud row is older than the local one', () async {
      await seedHomeData(a);
      await crypt(a, 'a', k1).start(FirstSignInChoice.merge);
      await crypt(b, 'b', k1).start(FirstSignInChoice.merge);
      await a.customStatement("update accounts set title = 'нова', modified = '2026-12-08T00:00:00.000Z' where uid = 'card'");
      await crypt(a, 'a', k1).sync();
      // B edits the same row later, but now holds a stale key.
      await b.customStatement("update accounts set title = 'з B', modified = '2026-12-09T00:00:00.000Z' where uid = 'card'");
      final calls = cloud.putCalls;
      final r = await crypt(b, 'b', k2).sync();
      expect(r.needsPassword, isTrue);
      expect(cloud.putCalls, calls, reason: 'nothing pushed with a stale key');
    });

    test('re-upload after a password reset rewrites the cloud with the new key', () async {
      await seedHomeData(a);
      await crypt(a, 'a', k1).start(FirstSignInChoice.merge);
      await crypt(a, 'a', k2).reupload();
      expect(cloud.docs.length, (await rows(a, 'accounts')).length + 3 + 5);
      final r = await crypt(b, 'b', k2).start(FirstSignInChoice.merge);
      expect(r.needsPassword, isFalse);
      expect(await rows(b, 'txns'), await rows(a, 'txns'));
    });
  });
}
