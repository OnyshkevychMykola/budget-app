/// The household account signed in on this phone.
class AuthUser {
  const AuthUser({required this.uid, required this.email});

  /// Also the household id.
  final String uid;
  final String email;
}

/// Why an auth call failed; [code] is mapped to Ukrainian copy by the UI.
class AuthException implements Exception {
  const AuthException(this.code);

  /// `wrong-credentials`, `email-in-use`, `weak-password`, `network`,
  /// `not-configured` or anything else.
  final String code;

  String get message => switch (code) {
        'wrong-credentials' => 'Неправильний email або пароль',
        'email-in-use' => 'Цей email уже зареєстровано',
        'weak-password' => 'Пароль має бути не коротший за 6 символів',
        'network' => "Немає з'єднання з інтернетом",
        'not-configured' => 'Синхронізацію ще не налаштовано',
        'invalid-email' => 'Неправильний email',
        'too-many-requests' => 'Забагато спроб, спробуйте пізніше',
        _ => 'Не вдалося увійти',
      };

  @override
  String toString() => message;
}

abstract class AuthService {
  /// The current user; emits on sign-in and sign-out.
  Stream<AuthUser?> user();
  Future<AuthUser> signIn(String email, String password);
  Future<AuthUser> register(String email, String password);
  Future<void> resetPassword(String email);
  Future<void> signOut();
}

/// Until Firebase is wired: nobody is signed in and signing in explains why.
class UnconfiguredAuthService implements AuthService {
  const UnconfiguredAuthService();

  @override
  Stream<AuthUser?> user() => Stream.value(null);
  @override
  Future<AuthUser> signIn(String email, String password) => throw const AuthException('not-configured');
  @override
  Future<AuthUser> register(String email, String password) => throw const AuthException('not-configured');
  @override
  Future<void> resetPassword(String email) => throw const AuthException('not-configured');
  @override
  Future<void> signOut() async {}
}
