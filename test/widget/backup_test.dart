import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/backup/own_backup.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/platform/backup_io.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/seed.dart';
import '../support/settle.dart';

class FakeIo extends BackupIo {
  FakeIo(this.dir);
  final Directory dir;
  Uint8List? picked;
  final shared = <File>[];

  @override
  Future<Directory> tempDir() async => dir;
  @override
  Future<Directory> docsDir() async => dir;
  @override
  Future<Uint8List?> pickFile() async => picked;
  @override
  Future<void> share(File file) async => shared.add(file);
}

void main() {
  late AppDatabase db;
  late FakeIo io;
  late Directory dir;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  setUp(() {
    dir = Directory.systemTemp.createTempSync('backup_widget');
    io = FakeIo(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> open(WidgetTester t, String location) async {
    db = AppDatabase(NativeDatabase.memory());
    await t.runAsync(() => seedAccount(db, 'other', 'UAH', title: 'Інший'));
    usePhoneSize(t, height: 1400);
    await pumpApp(t, db, location: location, overrides: [today, backupIoProvider.overrideWithValue(io)]);
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pump();
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  /// A real backup of another database (Картка + Долари).
  Future<Uint8List> otherBackup(WidgetTester t) async => (await t.runAsync(() async {
        final src = AppDatabase(NativeDatabase.memory());
        await seedHomeData(src);
        final f = await exportBackup(src, dir, now: DateTime(2026, 12, 1));
        await src.close();
        return f.readAsBytes();
      }))!;

  Future<List<String>> titles(WidgetTester t) async =>
      [for (final a in (await t.runAsync(() => db.select(db.accounts).get()))!) a.title];

  testWidgets('create shares an .obrbackup file', (t) async {
    await open(t, '/settings/backup');
    expect(find.text('Резервна копія'), findsOneWidget);
    expect(find.text('Скасувати останнє відновлення'), findsNothing);
    await tap(t, find.text('Створити резервну копію'));
    // Real file I/O: give it time outside the fake clock.
    for (var i = 0; i < 50 && io.shared.isEmpty; i++) {
      await settleDb(t, rounds: 1);
    }
    expect(find.byType(SnackBar), findsNothing);
    expect(io.shared.single.path, endsWith('.obrbackup'));
    await disposeApp(t, db);
  });

  testWidgets('restore asks, replaces the data live and can be undone', (t) async {
    await open(t, '/settings/backup');
    io.picked = await otherBackup(t);
    await tap(t, find.text('Відновити з файлу'));
    expect(find.text('Поточні дані буде замінено. Продовжити?'), findsOneWidget);
    await tap(t, find.text('НІ'));
    expect(await titles(t), ['Інший']);

    await tap(t, find.text('Відновити з файлу'));
    await tap(t, find.text('ТАК'));
    expect(find.text('Дані відновлено'), findsOneWidget);
    expect(await titles(t), unorderedEquals(['Картка', 'Долари']));

    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/accounts');
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Картка'), findsOneWidget);
    expect(find.text('Долари'), findsOneWidget);

    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/settings/backup');
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await tap(t, find.text('Скасувати останнє відновлення'));
    await tap(t, find.text('ТАК'));
    expect(await titles(t), ['Інший']);
    expect(find.text('Скасувати останнє відновлення'), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('a foreign file is refused with its message and nothing changes', (t) async {
    await open(t, '/settings/backup');
    io.picked = Uint8List.fromList(List.generate(300, (i) => i % 256));
    await tap(t, find.text('Відновити з файлу'));
    expect(find.text('Це не резервна копія ObrBudget.'), findsOneWidget);
    expect(find.text('Поточні дані буде замінено. Продовжити?'), findsNothing);
    expect(await titles(t), ['Інший']);
    await disposeApp(t, db);
  });

  testWidgets('delete all data needs the exact word, then shows the start card', (t) async {
    final undo = File('${dir.path}/obr_budget.before-restore.sqlite')..writeAsStringSync('old data');
    await open(t, '/settings');
    await tap(t, find.text('Видалити всі дані'));
    await t.enterText(find.byKey(const Key('confirm-word')), 'видалити');
    await t.pump();
    await tap(t, find.text('ТАК'));
    expect(await titles(t), ['Інший']);

    await t.enterText(find.byKey(const Key('confirm-word')), 'ВИДАЛИТИ');
    await t.pump();
    await tap(t, find.text('ТАК'));
    for (final table in db.allTables) {
      expect(await t.runAsync(() => db.select(table).get()), isEmpty, reason: table.actualTableName);
    }
    expect(find.text('Ще немає рахунків'), findsOneWidget);
    expect(undo.existsSync(), isFalse, reason: 'nothing to bring the data back from');
    await disposeApp(t, db);
  });
}
