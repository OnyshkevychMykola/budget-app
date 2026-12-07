import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/legacy/legacy_reader.dart';

import '../fixtures/legacy_fixture.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('reader_test'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Matcher throwsLegacy() => throwsA(isA<LegacyBackupException>());

  test('reads accounts, categories, transactions, transfers and rates', () async {
    final b = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    expect(b.accounts, hasLength(5));
    expect(b.categories, hasLength(3));
    expect(b.txns, hasLength(5));
    expect(b.transfers, hasLength(3));
    expect(b.rates.map((r) => '${r.from}>${r.to}'), containsAll(['USD>UAH', 'ct:BTC>UAH']));
    expect(b.defaultCurrency, 'UAH');
  });

  test('resolves live links and leaves removed links unresolved', () async {
    final b = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    final cafe = b.txns.firstWhere((t) => t.uid == 'cafeTx');
    expect(cafe.accountUid, 'main');
    expect(cafe.categoryUid, 'cafe1');
    expect(b.txns.firstWhere((t) => t.uid == 'orphan').accountUid, isNull);
    final btc = b.transfers.firstWhere((t) => t.toCurrencyCode == 'ct:BTC');
    expect(btc.toAmount, 161);
    expect(btc.fromAccountUid, 'main');
    expect(btc.toAccountUid, 'btc1');
  });

  test('keeps legacy nulls and flags as they are', () async {
    final b = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    final usd = b.txns.firstWhere((t) => t.uid == 'usdTx');
    expect(usd.accountCurrencyCode, isNull);
    expect(usd.amountInAccountCurrency, isNull);
    expect(usd.realCurrencyCode, 'USD');
    expect(usd.amountInRealCurrency, 2000);
    expect(b.txns.firstWhere((t) => t.uid == 'removedTx').isRemoved, isTrue);
    expect(b.accounts.firstWhere((a) => a.uid == 'old').isRemoved, isTrue);
    expect(b.accounts.firstWhere((a) => a.uid == 'main').color, 4288394894);
  });

  test('same-currency transfer keeps the receiver side empty, as stored', () async {
    final b = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    final t = b.transfers.firstWhere((t) => t.uid == 'trSame');
    expect(t.toAmount, isNull);
    expect(t.toCurrencyCode, isNull);
    expect(t.fromAmount, 100000);
    expect(t.toAccountUid, 'card');
  });

  test('reads the old app balance cache', () async {
    final b = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    expect(b.legacyBalances['main'], 1914362);
    expect(b.legacyBalances['card'], 100000);
  });

  test('cleans up extracted files', () async {
    await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
    expect(tmp.listSync(), isEmpty);
  });

  test('rejects unknown backup version', () async {
    await expectLater(
        readLegacyBackup(buildLegacyBackup(opts: const LegacyFixtureOptions(metaVersion: 2)), tempDir: tmp),
        throwsLegacy());
    expect(tmp.listSync(), isEmpty);
  });

  test('rejects truncated zip', () async {
    await expectLater(
        readLegacyBackup(buildLegacyBackup(opts: const LegacyFixtureOptions(corruptZip: true)), tempDir: tmp),
        throwsLegacy());
  });

  test('rejects a file that is not a zip', () async {
    await expectLater(readLegacyBackup(Uint8List.fromList(utf8.encode('hello')), tempDir: tmp), throwsLegacy());
  });

  test('rejects a backup without a required table', () async {
    await expectLater(
        readLegacyBackup(buildLegacyBackup(opts: const LegacyFixtureOptions(dropTransferTable: true)), tempDir: tmp),
        throwsLegacy());
    expect(tmp.listSync(), isEmpty);
  });

  test('error message is Ukrainian', () async {
    try {
      await readLegacyBackup(Uint8List.fromList(utf8.encode('hello')), tempDir: tmp);
      fail('should throw');
    } on LegacyBackupException catch (e) {
      expect(e.message, contains('бекап'));
    }
  });
}
