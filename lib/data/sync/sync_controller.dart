import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'auth_service.dart';
import 'cloud_store.dart';
import 'crypto_codec.dart';
import 'sync_engine.dart';
import 'synced_tables.dart';
import '../../providers.dart';

class SyncState {
  const SyncState({this.user, this.busy = false, this.lastSync, this.error, this.ask, this.needsPassword = false});

  final AuthUser? user;
  final bool busy;
  final DateTime? lastSync;
  final String? error;

  /// Set while the first sign-in waits for «Об'єднати» / «Замінити».
  final FirstSignIn? ask;

  /// No usable key on this phone: ask for the household password.
  final bool needsPassword;

  SyncState copyWith({AuthUser? user, bool clearUser = false, bool? busy, DateTime? lastSync, String? error,
          bool clearError = false, FirstSignIn? ask, bool clearAsk = false, bool? needsPassword}) =>
      SyncState(
        user: clearUser ? null : (user ?? this.user),
        busy: busy ?? this.busy,
        lastSync: lastSync ?? this.lastSync,
        error: clearError ? null : (error ?? this.error),
        ask: clearAsk ? null : (ask ?? this.ask),
        needsPassword: needsPassword ?? this.needsPassword,
      );
}

/// Signs in, runs the first sign-in, and keeps syncing: on start, on resume
/// ([syncNow] from the app), ~3 s after local changes and when the cloud
/// changes. Never runs two syncs at once.
class SyncController extends Notifier<SyncState> {
  AppDatabase _db() => ref.read(databaseProvider);
  AuthService _auth() => ref.read(authServiceProvider);
  CloudStore _cloudFor(String household) => ref.read(cloudStoreProvider(household));

  static const debounce = Duration(seconds: 3);

  SyncEngine? _engine;
  StreamSubscription<void>? _cloudSub, _localSub;
  StreamSubscription<AuthUser?>? _authSub;
  Timer? _timer;

  /// Every engine call runs through this chain, one at a time.
  Future<void> _tail = Future.value();

  /// Bumped when the user or engine changes; queued jobs of an older
  /// generation do nothing.
  int _gen = 0;

  /// True only once this household is started (no question pending).
  bool _ready = false;
  bool _syncQueued = false;

  Future<void> _serial(Future<void> Function() job) {
    final next = _tail.then((_) => job()).catchError((Object e, StackTrace st) => debugPrint('sync job: $e\n$st'));
    _tail = next;
    return next;
  }

  @override
  SyncState build() {
    ref.onDispose(_detach);
    ref.onDispose(() => _authSub?.cancel());
    _authSub = _auth().user().listen(_onUser);
    return const SyncState();
  }

  void _detach() {
    _gen++;
    _ready = false;
    _timer?.cancel();
    _cloudSub?.cancel();
    _localSub?.cancel();
    _cloudSub = _localSub = null;
    _engine = null;
  }

  Future<String> _device() async {
    final db = _db();
    final row = await (db.select(db.settings)..where((s) => s.key.equals('sync.device'))).getSingleOrNull();
    if (row != null) return row.value;
    final id = const Uuid().v4();
    await db.into(db.settings).insert(SettingsCompanion.insert(key: 'sync.device', value: id));
    return id;
  }

  Future<void> _onUser(AuthUser? u) async {
    if (u?.uid == state.user?.uid) return;
    _detach();
    if (u == null) {
      state = state.copyWith(clearUser: true, clearAsk: true, busy: false);
      return;
    }
    state = state.copyWith(user: u, clearError: true);
    final key = await ref.read(keyStoreProvider).read(u.uid);
    if (key == null) {
      state = state.copyWith(needsPassword: true);
      return;
    }
    await _open(u, key);
  }

  /// [fullResync] after the password was typed again: re-check every row.
  Future<void> _open(AuthUser u, List<int> key, {bool fullResync = false}) async {
    _detach();
    final gen = _gen;
    state = state.copyWith(needsPassword: false);
    final engine = SyncEngine(_db(), _cloudFor(u.uid), CryptoCodec(key), device: await _device(), householdId: u.uid);
    _engine = engine;
    FirstSignIn? first;
    await _serial(() => _guard(() async {
          if (gen != _gen) return;
          first = await engine.inspect();
          if (fullResync && first == FirstSignIn.ready) await engine.resetSyncState();
        }));
    if (gen != _gen) return;
    switch (first) {
      case FirstSignIn.ready:
        _ready = true;
        _attach();
        await syncNow();
      case FirstSignIn.upload || FirstSignIn.download:
        await resolve(FirstSignInChoice.merge);
      case FirstSignIn.choose || FirstSignIn.replaceOnly:
        state = state.copyWith(ask: first);
      case null:
        break;
    }
  }

  /// Answers the first sign-in question.
  Future<void> resolve(FirstSignInChoice choice) async {
    final e = _engine;
    if (e == null) return;
    final gen = _gen;
    state = state.copyWith(clearAsk: true, busy: true);
    await _serial(() => _guard(() async {
          if (gen != _gen) return;
          if (_locked(await e.start(choice))) return;
          _ready = true;
          state = state.copyWith(lastSync: DateTime.now());
          _attach();
        }));
    state = state.copyWith(busy: false);
  }

  void _attach() {
    final e = _engine;
    if (e == null) return;
    _cloudSub ??= e.cloud.changes().listen((_) => syncNow());
    final db = _db();
    _localSub ??= db
        .tableUpdates(TableUpdateQuery.allOf([for (final t in syncedTables) TableUpdateQuery.onTableName(t.name)]))
        .listen((_) {
      _timer?.cancel();
      _timer = Timer(debounce, syncNow);
    });
  }

  /// Queues one sync (several requests while one waits collapse into it).
  Future<void> syncNow() async {
    final e = _engine;
    if (e == null || !_ready) return;
    if (_syncQueued) return _tail;
    _syncQueued = true;
    final gen = _gen;
    await _serial(() async {
      _syncQueued = false;
      if (gen != _gen) return;
      state = state.copyWith(busy: true);
      await _guard(() async {
        if (_locked(await e.sync())) return;
        state = state.copyWith(lastSync: DateTime.now(), clearError: true);
      });
      state = state.copyWith(busy: false);
    });
  }

  /// A stale key: stop syncing and ask for the password.
  bool _locked(SyncResult r) {
    if (!r.needsPassword) return false;
    _detach();
    state = state.copyWith(needsPassword: true);
    return true;
  }

  Future<List<int>> _keyFor(AuthUser u, String password) async {
    final key = await ref.read(keyDerivationProvider)(password, u.uid);
    await ref.read(keyStoreProvider).write(u.uid, key);
    return key;
  }

  /// The household password typed again (after a change on another phone).
  Future<void> unlock(String password) async {
    final u = state.user;
    if (u == null) return;
    state = state.copyWith(busy: true, clearError: true);
    await _open(u, await _keyFor(u, password), fullResync: true);
    state = state.copyWith(busy: false);
  }

  /// After a password reset: rewrite the cloud from this phone with [password].
  Future<void> reupload(String password) async {
    final u = state.user;
    if (u == null) return;
    state = state.copyWith(busy: true, clearError: true, needsPassword: false);
    final key = await _keyFor(u, password);
    _detach();
    final gen = _gen;
    final engine = SyncEngine(_db(), _cloudFor(u.uid), CryptoCodec(key), device: await _device(), householdId: u.uid);
    _engine = engine;
    await _serial(() => _guard(() async {
          if (gen != _gen) return;
          await engine.reupload();
          _ready = true;
          state = state.copyWith(lastSync: DateTime.now());
          _attach();
        }));
    state = state.copyWith(busy: false);
  }

  Future<void> _guard(Future<void> Function() job) async {
    try {
      await job();
    } on CloudException catch (e) {
      state = state.copyWith(error: "Не вдалося синхронізувати: ${e.message}");
    } catch (e, st) {
      debugPrint('sync failed: $e\n$st');
      state = state.copyWith(error: 'Не вдалося синхронізувати');
    }
  }

  /// Signs in and derives the household key from [password] (kept on the phone).
  Future<void> signIn(String email, String password) =>
      _authCall(() async => _keyFor(await _auth().signIn(email.trim(), password), password));

  Future<void> register(String email, String password) =>
      _authCall(() async => _keyFor(await _auth().register(email.trim(), password), password));

  Future<void> resetPassword(String email) => _authCall(() => _auth().resetPassword(email.trim()));

  Future<void> _authCall(Future<void> Function() call) async {
    state = state.copyWith(clearError: true);
    try {
      await call();
      // The auth stream may have arrived before the key was stored.
      final u = state.user;
      if (u != null && state.needsPassword) {
        final key = await ref.read(keyStoreProvider).read(u.uid);
        if (key != null) await _open(u, key);
      }
    } on AuthException catch (e) {
      state = state.copyWith(error: e.message);
    }
  }

  /// Waits for a running sync, then signs out. Local data stays; with
  /// [forgetKey] the household key is removed from this phone too.
  Future<void> signOut({bool forgetKey = false}) async {
    final uid = state.user?.uid;
    _detach();
    await _tail;
    if (forgetKey && uid != null) await ref.read(keyStoreProvider).delete(uid);
    await _auth().signOut();
    state = state.copyWith(clearUser: true, clearAsk: true, busy: false);
  }
}
