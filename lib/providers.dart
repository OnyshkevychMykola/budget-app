import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/ai/ai_key_store.dart';
import 'data/db/app_database.dart';
import 'data/repo/accounts_repo.dart';
import 'data/repo/categories_repo.dart';
import 'data/repo/ledger_repo.dart';
import 'data/repo/rates_service.dart';
import 'data/repo/reminders_repo.dart';
import 'data/repo/settings_repo.dart';
import 'platform/http_client.dart';
import 'data/repo/summary.dart';
import 'data/repo/transfer_repo.dart';
import 'data/repo/txn_repo.dart';
import 'data/sync/auth_service.dart';
import 'data/sync/cloud_store.dart';
import 'data/sync/crypto_codec.dart';
import 'data/sync/key_store.dart';
import 'data/sync/sync_controller.dart';

export 'data/repo/summary.dart' show AccountsSummary;
export 'platform/http_client.dart' show httpClientProvider;

/// Today's date; tests pin it.
final todayProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.openFile();
  ref.onDispose(db.close);
  return db;
});

final accountsRepoProvider = Provider((ref) => AccountsRepo(ref.watch(databaseProvider)));
final ledgerRepoProvider = Provider((ref) => LedgerRepo(ref.watch(databaseProvider)));
final categoriesRepoProvider = Provider((ref) => CategoriesRepo(ref.watch(databaseProvider)));
final txnRepoProvider = Provider((ref) => TxnRepo(ref.watch(databaseProvider)));
final remindersRepoProvider = Provider((ref) => RemindersRepo(ref.watch(databaseProvider)));
final settingsRepoProvider = Provider((ref) => SettingsRepo(ref.watch(databaseProvider)));
final ratesServiceProvider = Provider((ref) => RatesService(
    ref.watch(databaseProvider), ref.watch(httpClientProvider), ref.watch(settingsRepoProvider)));
final transferRepoProvider = Provider((ref) => TransferRepo(ref.watch(databaseProvider)));

/// Recomputes whenever accounts, transactions, transfers, rates or settings change.
final balancesProvider = StreamProvider<AccountsSummary>((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .customSelect('select 1', readsFrom: {db.accounts, db.txns, db.transfers, db.rates, db.settings})
      .watch()
      .asyncMap((_) => computeSummary(db));
});

/// Every category by uid (both types, archived and removed too, so old
/// transactions keep their category name), live.
final categoriesByUidProvider = StreamProvider<Map<String, Category>>((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .select(db.categories)
      .watch()
      .map((list) => {for (final c in list) c.uid: c});
});


/// All stored settings as a key/value map, live.
final settingsProvider =
    StreamProvider<Map<String, String>>((ref) => ref.watch(settingsRepoProvider).watchAll());

/// Display preferences; null until the settings table has been read.
final prefsProvider = Provider<Prefs?>((ref) {
  final m = ref.watch(settingsProvider).value;
  return m == null ? null : Prefs.fromMap(m);
});

/// Who is signed in for sync; Firebase replaces it once configured.
final authServiceProvider = Provider<AuthService>((ref) => const UnconfiguredAuthService());

/// One household's cloud rows; Firebase replaces it once configured.
final cloudStoreProvider = Provider.family<CloudStore, String>(
    (ref, household) => throw UnimplementedError('cloud store not configured'));

/// Where the household key is kept (Android Keystore in the app).
final keyStoreProvider = Provider<KeyStore>((ref) => const SecureKeyStore());

/// Password → key; tests use cheap parameters.
final keyDerivationProvider =
    Provider<Future<List<int>> Function(String password, String household)>((ref) => deriveKeyInBackground);

final aiKeyStoreProvider = Provider<AiKeyStore>((ref) => const SecureAiKeyStore());
final aiKeyProvider = FutureProvider<String?>((ref) => ref.watch(aiKeyStoreProvider).read());
final aiEnabledProvider = Provider<bool>((ref) => ref.watch(settingsProvider).value?['ai.enabled'] == '1');

/// The «✨» button shows only when the assistant is on and a key is stored.
final aiReadyProvider =
    Provider<bool>((ref) => ref.watch(aiEnabledProvider) && (ref.watch(aiKeyProvider).value ?? '').isNotEmpty);

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);
