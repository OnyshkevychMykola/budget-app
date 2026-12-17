import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/sync/crypto_codec.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';
import 'package:obr_budget/data/sync/key_store.dart';
import 'package:obr_budget/data/sync/sync_engine.dart';
import 'package:obr_budget/platform/backup_io.dart';
import 'package:obr_budget/providers.dart';

import '../support/app.dart';
import '../support/fake_auth.dart';
import '../support/fake_cloud.dart';
import '../support/seed.dart';
import '../support/settle.dart';

class _TmpIo extends BackupIo {
  _TmpIo(this.dir);
  final Directory dir;
  @override
  Future<Directory> tempDir() async => dir;
  @override
  Future<Directory> docsDir() async => dir;
}

void main() {
  late AppDatabase db;
  late FakeAuthService auth;
  late Map<String, FakeCloudStore> clouds;
  late MemoryKeyStore keys;
  final today = todayProvider.overrideWithValue(() => DateTime(2026, 12, 7));

  FakeCloudStore cloudOf(String household) => clouds.putIfAbsent(household, FakeCloudStore.new);

  setUp(() {
    auth = FakeAuthService(accounts: {'fam@x.ua': ('secret1', 'h1'), 'other@x.ua': ('secret2', 'h2')});
    clouds = {};
    keys = MemoryKeyStore();
  });

  Future<void> open(WidgetTester t, {Future<void> Function()? seed, String location = '/settings/sync'}) async {
    db = AppDatabase(NativeDatabase.memory());
    if (seed != null) await t.runAsync(seed);
    usePhoneSize(t, height: 1400);
    await pumpApp(t, db, location: location, overrides: [
      today,
      authServiceProvider.overrideWithValue(auth),
      cloudStoreProvider.overrideWith((ref, h) => cloudOf(h)),
      backupIoProvider.overrideWithValue(_TmpIo(Directory.systemTemp.createTempSync('sync_test'))),
      keyStoreProvider.overrideWithValue(keys),
      keyDerivationProvider.overrideWithValue((pw, h) => deriveKey(pw, h, memory: 64, iterations: 1)),
    ]);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pump();
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
  }

  Future<void> signIn(WidgetTester t, String email, String password, {String button = 'Увійти'}) async {
    await t.enterText(find.byKey(const Key('email')), email);
    await t.enterText(find.byKey(const Key('password')), password);
    await tap(t, find.text(button));
  }

  /// Puts household [h]'s data into its cloud from another phone, encrypted
  /// with [password]'s key (plain when null).
  Future<void> otherPhoneUploads(WidgetTester t, String h, {String? password}) => t.runAsync(() async {
        final other = AppDatabase(NativeDatabase.memory());
        await seedAccount(other, 'cash', 'UAH', title: 'Готівка');
        final codec = password == null
            ? const PlainCodec()
            : CryptoCodec(await deriveKey(password, h, memory: 64, iterations: 1)) as DocCodec;
        await SyncEngine(other, cloudOf(h), codec, device: 'x', householdId: h).start(FirstSignInChoice.merge);
        await other.close();
      });

  Future<List<String>> accountTitles(WidgetTester t) async =>
      [for (final a in (await t.runAsync(() => db.select(db.accounts).get()))!) a.title];

  testWidgets('settings lead to Синхронізація; registering uploads local data', (t) async {
    await open(t, location: '/settings', seed: () => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    expect(find.text('Синхронізація'), findsOneWidget);
    expect(find.descendant(of: find.widgetWithText(ListTile, 'Синхронізація'), matching: find.text('Вимкнено')),
        findsOneWidget);
    await tap(t, find.text('Синхронізація'));
    expect(find.textContaining('Один обліковий запис на всю сім'), findsOneWidget);
    await signIn(t, 'new@x.ua', 'secret3', button: "Створити обліковий запис сім'ї");
    expect(find.text('new@x.ua'), findsOneWidget);
    expect(find.textContaining('Остання синхронізація:'), findsOneWidget);
    expect(cloudOf('uid-new@x.ua').docs.map((d) => d.uid), ['card']);
    expect(cloudOf('uid-new@x.ua').docs.single.enc, 1, reason: 'encrypted');
    expect(cloudOf('uid-new@x.ua').docs.single.data.contains('Картка'), isFalse);
    await disposeApp(t, db);
  });

  testWidgets('wrong password is explained', (t) async {
    await open(t);
    await signIn(t, 'fam@x.ua', 'nope');
    expect(find.text('Неправильний email або пароль'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('cloud and phone both have data: replace keeps the cloud', (t) async {
    await open(t, seed: () => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    await otherPhoneUploads(t, 'h1');
    await signIn(t, 'fam@x.ua', 'secret1');
    expect(find.text("У хмарі вже є дані цієї сім'ї."), findsOneWidget);
    expect(find.text("Об'єднати"), findsOneWidget);
    await tap(t, find.text('Замінити даними з хмари'));
    expect(await accountTitles(t), ['Готівка']);
    await disposeApp(t, db);
  });

  testWidgets('another household on a phone with data only offers replace; sign-out keeps data', (t) async {
    await open(t, seed: () => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    await signIn(t, 'fam@x.ua', 'secret1');
    await tap(t, find.text('Вийти'));
    expect(await accountTitles(t), ['Картка'], reason: 'local data stays after sign-out');
    await otherPhoneUploads(t, 'h2');
    await signIn(t, 'other@x.ua', 'secret2');
    expect(find.text("Об'єднати"), findsNothing);
    await tap(t, find.text('Замінити даними з хмари'));
    expect(await accountTitles(t), ['Готівка']);
    await disposeApp(t, db);
  });

  testWidgets('a local edit reaches the cloud about 3 s later', (t) async {
    await open(t);
    await signIn(t, 'fam@x.ua', 'secret1');
    await t.runAsync(() => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    await t.pump();
    expect(cloudOf('h1').docs, isEmpty);
    await t.pump(const Duration(seconds: 3));
    await settleDb(t);
    expect(cloudOf('h1').docs.map((d) => d.uid), ['card']);
    await disposeApp(t, db);
  });

  testWidgets('while signed in: restore is blocked, delete-all signs out', (t) async {
    await open(t, location: '/settings', seed: () => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    await tap(t, find.text('Синхронізація'));
    await signIn(t, 'fam@x.ua', 'secret1');
    await tap(t, find.byTooltip('Назад'));
    await tap(t, find.text('Резервна копія'));
    await tap(t, find.text('Відновити з файлу'));
    expect(find.text('Щоб відновити з файлу, спершу вийдіть із синхронізації.'), findsOneWidget);
    await tap(t, find.byTooltip('Назад'));
    await tap(t, find.text('Видалити всі дані'));
    expect(find.textContaining('Дані в хмарі залишаться.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('confirm-word')), 'ВИДАЛИТИ');
    await t.pump();
    await tap(t, find.text('ТАК'));
    expect(auth.current, isNull);
    expect(await accountTitles(t), isEmpty);
    expect(keys.keys, isEmpty, reason: 'the household key is wiped too');
    await disposeApp(t, db);
  });

  testWidgets('cloud encrypted with an older password asks for it, then opens', (t) async {
    await open(t);
    await otherPhoneUploads(t, 'h1', password: 'old-pass');
    await signIn(t, 'fam@x.ua', 'secret1');
    expect(find.textContaining("Введіть пароль сім'ї"), findsOneWidget);
    await t.enterText(find.byKey(const Key('unlock-password')), 'old-pass');
    await tap(t, find.text('Підтвердити'));
    expect(await accountTitles(t), ['Готівка']);
    expect(find.textContaining('Остання синхронізація:'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('no sync runs while the first sign-in is still being decided', (t) async {
    await open(t, seed: () => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    await otherPhoneUploads(t, 'h1', password: 'secret1');
    final cloud = cloudOf('h1')..gate = Completer<void>();
    await signIn(t, 'fam@x.ua', 'secret1');
    final c = ProviderScope.containerOf(t.element(find.byType(Scaffold).first));
    unawaited(c.read(syncControllerProvider.notifier).syncNow()); // e.g. the app resumed
    await t.pump();
    cloud.gate!.complete();
    cloud.gate = null;
    await settleDb(t);
    await t.pump(const Duration(seconds: 1));
    await settleDb(t);
    expect(find.text("У хмарі вже є дані цієї сім'ї."), findsOneWidget);
    expect(cloud.docs.where((d) => d.uid == 'card'), isEmpty, reason: 'nothing pushed before the choice');
    await tap(t, find.text('Замінити даними з хмари'));
    expect(await accountTitles(t), ['Готівка']);
    await disposeApp(t, db);
  });

  testWidgets('sign-out waits for a running sync', (t) async {
    await open(t, seed: () => seedAccount(db, 'card', 'UAH', title: 'Картка'));
    await signIn(t, 'fam@x.ua', 'secret1');
    await otherPhoneUploads(t, 'h1', password: 'secret1');
    final cloud = cloudOf('h1')..gate = Completer<void>();
    final c = ProviderScope.containerOf(t.element(find.byType(Scaffold).first));
    final running = c.read(syncControllerProvider.notifier).syncNow();
    await t.pump();
    var signedOut = false;
    final out = c.read(syncControllerProvider.notifier).signOut().then((_) => signedOut = true);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    expect(signedOut, isFalse, reason: 'still waiting for the sync');
    cloud.gate!.complete();
    cloud.gate = null;
    await t.runAsync(() => Future.wait<void>([running, out]));
    expect(signedOut, isTrue);
    await settleDb(t);
    await disposeApp(t, db);
  });
}
