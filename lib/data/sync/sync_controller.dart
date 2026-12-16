import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'auth_service.dart';
import 'cloud_store.dart';
import 'doc_codec.dart';
import 'sync_engine.dart';
import 'synced_tables.dart';
import '../../providers.dart';

class SyncState {
  const SyncState({this.user, this.busy = false, this.lastSync, this.error, this.ask});

  final AuthUser? user;
  final bool busy;
  final DateTime? lastSync;
  final String? error;

  /// Set while the first sign-in waits for «Об'єднати» / «Замінити».
  final FirstSignIn? ask;

  SyncState copyWith({AuthUser? user, bool clearUser = false, bool? busy, DateTime? lastSync, String? error,
          bool clearError = false, FirstSignIn? ask, bool clearAsk = false}) =>
      SyncState(
        user: clearUser ? null : (user ?? this.user),
        busy: busy ?? this.busy,
        lastSync: lastSync ?? this.lastSync,
        error: clearError ? null : (error ?? this.error),
        ask: clearAsk ? null : (ask ?? this.ask),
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
  bool _running = false, _again = false;

  @override
  SyncState build() {
    ref.onDispose(_detach);
    ref.onDispose(() => _authSub?.cancel());
    _authSub = _auth().user().listen(_onUser);
    return const SyncState();
  }

  void _detach() {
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
    _engine = SyncEngine(_db(), _cloudFor(u.uid), const PlainCodec(), device: await _device(), householdId: u.uid);
    await _guard(() async {
      final first = await _engine!.inspect();
      switch (first) {
        case FirstSignIn.ready:
          _attach();
          await syncNow();
        case FirstSignIn.upload || FirstSignIn.download:
          await resolve(FirstSignInChoice.merge);
        case FirstSignIn.choose || FirstSignIn.replaceOnly:
          state = state.copyWith(ask: first);
      }
    });
  }

  /// Answers the first sign-in question.
  Future<void> resolve(FirstSignInChoice choice) async {
    final e = _engine;
    if (e == null) return;
    state = state.copyWith(clearAsk: true, busy: true);
    await _guard(() async {
      await e.start(choice);
      state = state.copyWith(lastSync: DateTime.now());
      _attach();
    });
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

  Future<void> syncNow() async {
    final e = _engine;
    if (e == null || state.ask != null) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    state = state.copyWith(busy: true);
    await _guard(() async {
      await e.sync();
      state = state.copyWith(lastSync: DateTime.now(), clearError: true);
    });
    _running = false;
    state = state.copyWith(busy: false);
    if (_again) {
      _again = false;
      await syncNow();
    }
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

  Future<void> signIn(String email, String password) => _authCall(() => _auth().signIn(email.trim(), password));

  Future<void> register(String email, String password) => _authCall(() => _auth().register(email.trim(), password));

  Future<void> resetPassword(String email) => _authCall(() => _auth().resetPassword(email.trim()));

  Future<void> _authCall(Future<void> Function() call) async {
    state = state.copyWith(clearError: true);
    try {
      await call();
    } on AuthException catch (e) {
      state = state.copyWith(error: e.message);
    }
  }

  /// Local data stays.
  Future<void> signOut() async {
    _detach();
    await _auth().signOut();
    state = state.copyWith(clearUser: true, clearAsk: true, busy: false);
  }
}
