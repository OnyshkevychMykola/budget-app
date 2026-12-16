import 'package:firebase_auth/firebase_auth.dart';

import '../data/sync/auth_service.dart';

/// [AuthService] over Firebase Auth (email + password).
class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AuthUser? _map(User? u) => u == null ? null : AuthUser(uid: u.uid, email: u.email ?? '');

  @override
  Stream<AuthUser?> user() => _auth.authStateChanges().map(_map);

  Future<AuthUser> _call(Future<UserCredential> Function() f) async {
    try {
      return _map((await f()).user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_code(e.code));
    }
  }

  static String _code(String c) => switch (c) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' || 'invalid-email' => 'wrong-credentials',
        'email-already-in-use' => 'email-in-use',
        'weak-password' => 'weak-password',
        'network-request-failed' => 'network',
        _ => c,
      };

  @override
  Future<AuthUser> signIn(String email, String password) =>
      _call(() => _auth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<AuthUser> register(String email, String password) =>
      _call(() => _auth.createUserWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_code(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
