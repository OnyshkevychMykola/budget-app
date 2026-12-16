import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/backup/own_backup.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/summary.dart';

import '../fixtures/legacy_fixture.dart';
import '../support/seed.dart';

void main() {
  late Directory tmp;
  late AppDatabase src;
  late AppDatabase live;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('own_backup_test');
    src = AppDatabase(NativeDatabase.memory());
    live = AppDatabase(NativeDatabase.memory());
    await seedHomeData(src);
    await seedRate(src, 'USD', 'UAH', 41.5);
    await seedAccount(live, 'other', 'UAH', title: 'Інший');
  });

  tearDown(() async {
    await src.close();
    await live.close();
    tmp.deleteSync(recursive: true);
  });

  Future<Uint8List> exported() async =>
      (await exportBackup(src, tmp, now: DateTime(2026, 12, 14, 12, 5))).readAsBytes();

  Future<void> expectRejected(Uint8List bytes, String message) async {
    await expectLater(
        readOwnBackup(bytes, tmp), throwsA(isA<OwnBackupException>().having((e) => e.message, 'message', message)));
    final s = await computeSummary(live);
    expect(s.allAccounts.map((a) => a.title), ['Інший'], reason: 'live data untouched');
  }

  test('export names the file and holds meta + database', () async {
    final f = await exportBackup(src, tmp, now: DateTime(2026, 12, 14, 12, 5));
    expect(f.uri.pathSegments.last, 'ObrBudget_2026-12-14_12-05.obrbackup');
    final zip = ZipDecoder().decodeBytes(await f.readAsBytes());
    expect(zip.findFile('obr_budget.sqlite'), isNotNull);
    final meta = jsonDecode(utf8.decode(zip.findFile('meta.json')!.content)) as Map;
    expect(meta['app'], 'ObrBudget');
    expect(meta['schema'], 2);
    expect(meta['created'], isA<String>());
  });

  test('export → read → restore gives identical balances and keeps a before-restore copy', () async {
    final validated = await readOwnBackup(await exported(), tmp);
    final before = File('${tmp.path}/before.sqlite');
    await restoreBackup(live, validated, beforeRestore: before);

    final a = await computeSummary(src), b = await computeSummary(live);
    expect(b.allAccounts.map((x) => x.title), a.allAccounts.map((x) => x.title));
    expect(b.accounts.map((x) => x.$2), a.accounts.map((x) => x.$2));
    expect(b.totalInBase, a.totalInBase);
    expect(await live.select(live.txns).get(), hasLength(5));
    expect(before.existsSync(), isTrue);

    await undoRestore(live, beforeRestore: before);
    expect((await computeSummary(live)).allAccounts.map((x) => x.title), ['Інший']);
    expect(before.existsSync(), isFalse);
  });

  test('a legacy .mmbackup is not ours', () async {
    await expectRejected(buildLegacyBackup(), 'Це не резервна копія ObrBudget.');
  });

  test('a random zip is not ours', () async {
    final a = Archive()..addFile(ArchiveFile('a.txt', 3, utf8.encode('abc')));
    await expectRejected(Uint8List.fromList(ZipEncoder().encode(a)), 'Це не резервна копія ObrBudget.');
  });

  test('random bytes are not ours', () async {
    await expectRejected(Uint8List.fromList(List.generate(500, (i) => i * 7 % 256)), 'Це не резервна копія ObrBudget.');
  });

  test('a truncated backup is damaged', () async {
    final b = await exported();
    await expectRejected(Uint8List.sublistView(b, 0, b.length ~/ 2), 'Резервна копія пошкоджена.');
  });

  test('a backup whose database is garbage is damaged', () async {
    final a = Archive()
      ..addFile(ArchiveFile.string('meta.json', '{"app":"ObrBudget","schema":2,"created":"x"}'))
      ..addFile(ArchiveFile('obr_budget.sqlite', 4, utf8.encode('nope')));
    await expectRejected(Uint8List.fromList(ZipEncoder().encode(a)), 'Резервна копія пошкоджена.');
  });

  test('a backup from a newer schema is refused', () async {
    final zip = ZipDecoder().decodeBytes(await exported());
    final a = Archive()
      ..addFile(ArchiveFile.string('meta.json', '{"app":"ObrBudget","schema":3,"created":"x"}'))
      ..addFile(zip.findFile('obr_budget.sqlite')!);
    await expectRejected(Uint8List.fromList(ZipEncoder().encode(a)), 'Резервна копія з новішої версії застосунку.');
  });

  test('deleteAllData leaves zero rows in every table', () async {
    await deleteAllData(src);
    for (final t in src.allTables) {
      expect(await src.select(t).get(), isEmpty, reason: t.actualTableName);
    }
  });

  test('sync bookkeeping never travels in a backup', () async {
    await src.into(src.settings).insert(SettingsCompanion.insert(key: 'sync.householdId', value: 'other'));
    await src.into(src.cloudRows).insert(CloudRowsCompanion.insert(tableName_: 'accounts', uid: 'card', modified: 'm'));
    await live.into(live.settings).insert(SettingsCompanion.insert(key: 'sync.device', value: 'mine'));
    await live.into(live.cloudRows).insert(CloudRowsCompanion.insert(tableName_: 'accounts', uid: 'other', modified: 'x'));
    final validated = await readOwnBackup(await exported(), tmp);
    await restoreBackup(live, validated, beforeRestore: File('${tmp.path}/before.sqlite'));
    final settings = {for (final r in await live.select(live.settings).get()) r.key: r.value};
    expect(settings['sync.device'], 'mine');
    expect(settings.containsKey('sync.householdId'), isFalse);
    expect((await live.select(live.cloudRows).get()).map((r) => r.uid), ['other']);
  });
}
