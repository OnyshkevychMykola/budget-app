import 'dart:async';

import 'package:obr_budget/data/sync/auth_service.dart';

/// In-memory accounts: email → (password, uid).
class FakeAuthService implements AuthService {
  FakeAuthService({Map<String, (String, String)>? accounts}) : accounts = accounts ?? {};

  final Map<String, (String, String)> accounts;
  final _user = StreamController<AuthUser?>.broadcast();
  AuthUser? current;

  void _emit(AuthUser? u) {
    current = u;
    _user.add(u);
  }

  @override
  Stream<AuthUser?> user() async* {
    yield current;
    yield* _user.stream;
  }

  @override
  Future<AuthUser> signIn(String email, String password) async {
    final a = accounts[email];
    if (a == null || a.$1 != password) throw const AuthException('wrong-credentials');
    final u = AuthUser(uid: a.$2, email: email);
    _emit(u);
    return u;
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    if (accounts.containsKey(email)) throw const AuthException('email-in-use');
    accounts[email] = (password, 'uid-$email');
    return signIn(email, password);
  }

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<void> signOut() async => _emit(null);
}
