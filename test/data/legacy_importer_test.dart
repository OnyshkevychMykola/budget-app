import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/legacy/icon_map.dart';
import 'package:obr_budget/data/legacy/legacy_importer.dart';
import 'package:obr_budget/data/legacy/legacy_reader.dart';
import 'package:obr_budget/data/repo/summary.dart';

import '../fixtures/legacy_fixture.dart';

Future<int> countRows(AppDatabase db, String table) async =>
    (await db.customSelect('select count(*) c from $table where is_removed = 0').getSingle()).read<int>('c');

Future<int> countAll(AppDatabase db, String table) async =>
    (await db.customSelect('select count(*) c from $table').getSingle()).read<int>('c');

void main() {
  late AppDatabase db;
  late LegacyBackup backup;

  setUpAll(() async {
    final tmp = Directory.systemTemp.createTempSync('importer_test');
    backup = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    tmp.deleteSync(recursive: true);
  });
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('preview counts new records and orphans', () async {
    final p = await LegacyImporter(db).preview(backup);
    expect(p.newAccounts, 5);
    expect(p.newCategories, 3);
    expect(p.newTxns, 4); // salTx, cafeTx, removedTx, usdTx
    expect(p.skippedWithoutAccount, 1); // orphan
    expect(p.newTransfers, 3);
    expect(p.existingTxns, 0);
  });

  test('apply computes balances in account currency', () async {
    final r = await LegacyImporter(db).apply(backup);
    expect(r.balances['main'], 2500000 - 35000 - 450000 - 638 - 100000);
    expect(r.balances['card'], 100000);
    expect(r.balances['usd1'], 10000 - 2000);
    expect(r.balances['btc1'], 161);
    expect(r.balances.containsKey('old'), isFalse);
  });

  test('apply total in base converts with imported rates', () async {
    final r = await LegacyImporter(db).apply(backup);
    // main 1 914 362 + card 100 000 + usd 80.00*44.547398431931576 = 356 379 + btc 561
    expect(r.totalInBase, 1914362 + 100000 + 356379 + 561);
  });

  test('balances reconcile with the old app balance cache', () async {
    final r = await LegacyImporter(db).apply(backup);
    expect(r.mismatches, isEmpty);
  });

  test('import total equals the accounts screen total, archived accounts included the same way', () async {
    final b = LegacyBackup(
      accounts: const [
        LegacyAccount(uid: 'act', created: 'c', modified: 'm', title: 'Активний', icon: 'cash', color: 1, currencyCode: 'UAH'),
        LegacyAccount(
            uid: 'arc', created: 'c', modified: 'm', title: 'Архівний', icon: 'cash', color: 1, currencyCode: 'UAH', isActive: false),
      ],
      categories: const [],
      txns: const [
        LegacyTxn(uid: 't1', created: 'c', modified: 'm', type: 'Income', date: '2026-12-01', amountInDefaultCurrency: 100,
            amountInAccountCurrency: 100, accountCurrencyCode: 'UAH', accountUid: 'act'),
        LegacyTxn(uid: 't2', created: 'c', modified: 'm', type: 'Income', date: '2026-12-01', amountInDefaultCurrency: 500000,
            amountInAccountCurrency: 500000, accountCurrencyCode: 'UAH', accountUid: 'arc'),
      ],
      transfers: const [],
      rates: const [],
      defaultCurrency: 'UAH',
      legacyBalances: const {'act': 100, 'arc': 1},
    );
    final r = await LegacyImporter(db).apply(b);
    final s = await computeSummary(db);
    expect(r.totalInBase, s.totalInBase);
    expect(r.mismatches.single.title, 'Архівний');
    expect(r.mismatches.single.currencyCode, 'UAH');
  });

  test('a balance that differs from the old app is reported', () async {
    final b = LegacyBackup(
      accounts: backup.accounts,
      categories: backup.categories,
      txns: backup.txns,
      transfers: backup.transfers,
      rates: backup.rates,
      defaultCurrency: 'UAH',
      legacyBalances: {...backup.legacyBalances, 'main': 1},
    );
    final r = await LegacyImporter(db).apply(b);
    expect(r.mismatches, hasLength(1));
    expect(r.mismatches.single.accountUid, 'main');
    expect(r.mismatches.single.ours, 1914362);
    expect(r.mismatches.single.legacy, 1);
  });

  test('null account currency rows take real currency and amount', () async {
    await LegacyImporter(db).apply(backup);
    final usd = await (db.select(db.txns)..where((t) => t.uid.equals('usdTx'))).getSingle();
    expect(usd.accountCurrencyCode, 'USD');
    expect(usd.amountInAccountCurrency, 2000);
    expect(usd.realCurrencyCode, isNull);
    expect(usd.amountInRealCurrency, isNull);
    expect(usd.amountInDefaultCurrency, 8909);
    expect(usd.accountUid, 'usd1');
    expect(usd.categoryUid, 'cafe1');
  });

  test('removed legacy records stay removed', () async {
    await LegacyImporter(db).apply(backup);
    final rm = await (db.select(db.txns)..where((t) => t.uid.equals('removedTx'))).getSingle();
    expect(rm.isRemoved, isTrue);
    expect(await countRows(db, 'txns'), 3);
    expect(await countAll(db, 'txns'), 4);
  });

  test('second import of the same backup changes nothing', () async {
    final imp = LegacyImporter(db);
    await imp.apply(backup);
    final p2 = await imp.preview(backup);
    expect(p2.newTxns, 0);
    expect(p2.existingTxns, 4);
    expect(p2.newAccounts, 0);
    final r2 = await imp.apply(backup);
    expect(await countAll(db, 'txns'), 4);
    expect(await countAll(db, 'accounts'), 5);
    expect(r2.balances['main'], 2500000 - 35000 - 450000 - 638 - 100000);
  });

  test('icons are mapped; account icon keys stored', () async {
    await LegacyImporter(db).apply(backup);
    final main = await (db.select(db.accounts)..where((a) => a.uid.equals('main'))).getSingle();
    expect(main.icon, mapLegacyIcon('cash'));
    expect(main.color, 4288394894);
  });

  test('rates and default currency are imported', () async {
    await LegacyImporter(db).apply(backup);
    final rate = await (db.select(db.rates)..where((r) => r.fromCode.equals('USD'))).getSingle();
    expect(rate.value, 44.547398431931576);
    expect(rate.source, 'import');
    final s = await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingle();
    expect(s.value, 'UAH');
  });

  test('a corrupt record aborts the whole import and leaves the db empty', () async {
    final broken = backup.copyWithTxn(backup.txns.first.copyWith(
      uid: 'bad',
      accountCurrencyCode: null,
      amountInAccountCurrency: null,
      amountInRealCurrency: null,
    ));
    await expectLater(LegacyImporter(db).apply(broken), throwsA(isA<LegacyBackupException>()));
    expect(await countAll(db, 'accounts'), 0);
    expect(await countAll(db, 'txns'), 0);
  });

  group('impossible legacy data stops the import', () {
    LegacyBackup withLists({List<LegacyTxn>? txns, List<LegacyTransfer>? transfers}) => LegacyBackup(
          accounts: backup.accounts,
          categories: backup.categories,
          txns: txns ?? backup.txns,
          transfers: transfers ?? backup.transfers,
          rates: backup.rates,
          defaultCurrency: 'UAH',
        );

    Future<void> expectRejected(LegacyBackup b) async {
      await expectLater(LegacyImporter(db).apply(b), throwsA(isA<LegacyBackupException>()));
      expect(await countAll(db, 'accounts'), 0);
      expect(await countAll(db, 'transfers'), 0);
    }

    test('cross-currency transfer without receiver amount', () async {
      await expectRejected(withLists(transfers: [
        ...backup.transfers,
        const LegacyTransfer(uid: 'bad', created: 'c', modified: 'm', fromAmount: 450000, fromCurrencyCode: 'UAH',
            date: '2026-12-01', fromAccountUid: 'main', toAccountUid: 'usd1'),
      ]));
    });

    test('transaction without base-currency amount', () async {
      await expectRejected(withLists(txns: [
        ...backup.txns,
        const LegacyTxn(uid: 'bad', created: 'c', modified: 'm', type: 'Expense', date: '2026-12-01',
            amountInAccountCurrency: 100, accountCurrencyCode: 'UAH', accountUid: 'main'),
      ]));
    });

    test('transaction currency differs from its account currency', () async {
      await expectRejected(withLists(txns: [
        ...backup.txns,
        const LegacyTxn(uid: 'bad', created: 'c', modified: 'm', type: 'Expense', date: '2026-12-01',
            amountInDefaultCurrency: 9000, amountInRealCurrency: 2000, realCurrencyCode: 'EUR', accountUid: 'usd1'),
      ]));
    });

    test('transfer without sender amount', () async {
      await expectRejected(withLists(transfers: [
        ...backup.transfers,
        const LegacyTransfer(uid: 'bad', created: 'c', modified: 'm', fromCurrencyCode: 'UAH', toAmount: 1,
            toCurrencyCode: 'UAH', date: '2026-12-01', fromAccountUid: 'main', toAccountUid: 'card'),
      ]));
    });
  });

  test('same-currency transfer without receiver side credits the sender amount', () async {
    final r = await LegacyImporter(db).apply(backup);
    expect(r.balances['card'], 100000);
    final t = await (db.select(db.transfers)..where((t) => t.uid.equals('trSame'))).getSingle();
    expect(t.toAmount, 100000);
    expect(t.toCurrencyCode, 'UAH');
  });

  test('empty account titles get the old app default names', () async {
    LegacyAccount untitled(String uid) => LegacyAccount(
        uid: uid, created: 'c', modified: 'm', title: '', icon: 'cash', color: 1, currencyCode: 'UAH');
    final b = LegacyBackup(
      accounts: [untitled('main'), untitled('x1')],
      categories: const [],
      txns: const [],
      transfers: const [],
      rates: const [],
      defaultCurrency: 'UAH',
    );
    await LegacyImporter(db).apply(b);
    final titles = {for (final a in await db.select(db.accounts).get()) a.uid: a.title};
    expect(titles, {'main': 'Головний', 'x1': 'Без назви'});
  });

  group('mapLegacyIcon', () {
    const legacy = [
      'return', 'education', 'skiing', 'bill', 'present', 'sale', 'sport', 'funicular', 'bank', 'tennis',
      'brush', 'basket', 'family', 'percent', 'parachute', 'clothes', 'rent', 'heart', 'parking', 'money',
      'piggy_bank', 'prepaid', 'washer', 'pets', 'cafe', 'mobile', 'school_alt', 'home', 'payment',
      'purse', 'transport', 'products', 'love', 'cash', 'online_wallet', 'binance_usd', 'dollar', 'euro',
      'british_pound', 'safe', 'ethereum', 'bitcoin', 'solano',
    ];
    test('every known legacy icon maps to a real icon', () {
      for (final n in legacy) {
        expect(mapLegacyIcon(n), isNot('question'), reason: n);
        expect(iconKeys.contains(mapLegacyIcon(n)), isTrue, reason: n);
      }
    });
    test('other and unknown map to question', () {
      expect(mapLegacyIcon('other'), 'question');
      expect(mapLegacyIcon('definitely_unknown'), 'question');
    });
  });

  test('imported rates never replace api or manual rates', () async {
    Future<void> rate(String from, double v, String source) => db.into(db.rates).insert(RatesCompanion.insert(
        fromCode: from, toCode: 'UAH', value: v, modified: '2026-12-14T00:00:00Z', source: source));
    await rate('USD', 41.0, 'api');
    await rate('ct:BTC', 3000000, 'manual');
    await LegacyImporter(db).apply(backup);
    final rates = {for (final r in await db.select(db.rates).get()) r.fromCode: r};
    expect(rates['USD']!.value, 41.0);
    expect(rates['USD']!.source, 'api');
    expect(rates['ct:BTC']!.value, 3000000);
    expect(rates['ct:BTC']!.source, 'manual');
  });

  test('an all-zero balance cache is not compared', () async {
    final zero = LegacyBackup(
      accounts: backup.accounts,
      categories: backup.categories,
      txns: backup.txns,
      transfers: backup.transfers,
      rates: backup.rates,
      defaultCurrency: 'UAH',
      legacyBalances: {for (final k in backup.legacyBalances.keys) k: 0},
    );
    final r = await LegacyImporter(db).apply(zero);
    expect(r.mismatches, isEmpty);
  });

  test('a second import counts existing categories and transfers', () async {
    final imp = LegacyImporter(db);
    await imp.apply(backup);
    final p = await imp.preview(backup);
    expect(p.newCategories, 0);
    expect(p.existingCategories, 3);
    expect(p.newTransfers, 0);
    expect(p.existingTransfers, 3);
  });

  test('3 000 transactions import in under 10 s and still reconcile', () async {
    final tmp = Directory.systemTemp.createTempSync('importer_big');
    final big = await readLegacyBackup(
        buildLegacyBackup(
            opts: LegacyFixtureOptions(tweak: (d) {
          final ins = d.prepare('INSERT INTO `transaction` (uid, created, modified, type, amountInDefaultCurrency, '
              'amountInAccountCurrency, accountCurrencyCode, date, comment, v, isRemoved) '
              "VALUES (?, '2026-12-01T10:00:00.000000Z', '2026-12-01T10:00:00.000000Z', 'Income', 100, 100, 'UAH', "
              "'2026-12-01', '', 2, 0)");
          final link = d.prepare("INSERT INTO sync_link VALUES ('Transaction', ?, 'Account', 'card', "
              "'2026-12-01T10:00:00.000000Z', 0)");
          for (var i = 0; i < 3000; i++) {
            ins.execute(['big$i']);
            link.execute(['big$i']);
          }
          ins.close();
          link.close();
          d.execute("UPDATE account_balance SET value = value + 300000 WHERE uid = 'card'");
        })),
        tempDir: tmp);
    tmp.deleteSync(recursive: true);

    final sw = Stopwatch()..start();
    final r = await LegacyImporter(db).apply(big);
    sw.stop();
    expect(await countAll(db, 'txns'), 3004);
    expect(r.mismatches, isEmpty);
    expect(sw.elapsed, lessThan(const Duration(seconds: 10)));
    // ignore: avoid_print
    print('3 000-txn import: ${sw.elapsedMilliseconds} ms');
  });
}
