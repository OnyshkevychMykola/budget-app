import 'package:archive/archive.dart';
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

  test('a bad row becomes a LegacyBackupException, not a crash', () async {
    final bytes = buildLegacyBackup(
        opts: LegacyFixtureOptions(
            tweak: (d) => d.execute("INSERT INTO rates VALUES ('EUR', 'UAH', 'x', 'abc')")));
    await expectLater(
        readLegacyBackup(bytes, tempDir: tmp),
        throwsA(isA<LegacyBackupException>()
            .having((e) => e.message, 'message', startsWith('Бекап пошкоджений: '))));
    expect(tmp.listSync(), isEmpty);
  });

  test('timestamp dates are normalised to YYYY-MM-DD', () async {
    final bytes = buildLegacyBackup(
        opts: LegacyFixtureOptions(
            tweak: (d) => d.execute("UPDATE `transaction` SET date = '2026-11-30T21:15:00.000Z' WHERE uid = 'salTx'")));
    final b = await readLegacyBackup(bytes, tempDir: tmp);
    expect(b.txns.firstWhere((t) => t.uid == 'salTx').date, '2026-11-30');
  });

  test('an unreadable date is refused with a message', () async {
    final bytes = buildLegacyBackup(
        opts: LegacyFixtureOptions(tweak: (d) => d.execute("UPDATE `transfer` SET date = 'вчора' WHERE uid = 'trUsd'")));
    await expectLater(
        readLegacyBackup(bytes, tempDir: tmp),
        throwsA(isA<LegacyBackupException>().having((e) => e.message, 'message', contains('вчора'))));
  });

  test('a zip without backup_meta is not a backup', () async {
    await expectLater(
        readLegacyBackup(buildLegacyBackup(opts: const LegacyFixtureOptions(omitMeta: true)), tempDir: tmp),
        throwsA(isA<LegacyBackupException>().having((e) => e.message, 'message', contains('.mmbackup'))));
  });

  test('an .xlsx export is not a backup', () async {
    final a = Archive()
      ..addFile(ArchiveFile.string('[Content_Types].xml', '<Types/>'))
      ..addFile(ArchiveFile.string('xl/workbook.xml', '<workbook/>'));
    await expectLater(readLegacyBackup(Uint8List.fromList(ZipEncoder().encode(a)), tempDir: tmp),
        throwsA(isA<LegacyBackupException>().having((e) => e.message, 'message', contains('.mmbackup'))));
  });

  test('reads off the UI thread through a sendable helper', () async {
    final b = await readLegacyBackupOffThread(buildLegacyBackup(), tmp.path);
    expect(b.accounts, hasLength(5));
  });

  test('a removed row with a bad date does not block the import', () async {
    final bytes = buildLegacyBackup(
        opts: LegacyFixtureOptions(tweak: (d) => d.execute("UPDATE `transaction` SET date = NULL WHERE uid = 'removedTx'")));
    final b = await readLegacyBackup(bytes, tempDir: tmp);
    expect(b.txns.firstWhere((t) => t.uid == 'removedTx').date, '2026-12-01');
  });
}
