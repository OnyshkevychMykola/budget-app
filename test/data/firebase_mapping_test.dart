import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/sync/auth_service.dart';
import 'package:obr_budget/platform/firebase_auth_service.dart';
import 'package:obr_budget/platform/firestore_cloud_store.dart';

void main() {
  test('Firestore error codes become Ukrainian messages', () {
    expect(cloudErrorMessage('unavailable', 'Service unavailable'), "немає з'єднання");
    expect(cloudErrorMessage('deadline-exceeded', 'x'), "немає з'єднання");
    expect(cloudErrorMessage('permission-denied', 'x'), 'немає доступу — увійдіть знову');
    expect(cloudErrorMessage('unauthenticated', 'x'), 'немає доступу — увійдіть знову');
    expect(cloudErrorMessage('internal', 'Boom'), 'помилка сервера (internal)');
  });

  test('Firebase auth codes map to the app codes and copy', () {
    expect(authCode('invalid-credential'), 'wrong-credentials');
    expect(authCode('invalid-email'), 'invalid-email');
    expect(const AuthException('invalid-email').message, 'Неправильний email');
    expect(authCode('too-many-requests'), 'too-many-requests');
    expect(const AuthException('too-many-requests').message, 'Забагато спроб, спробуйте пізніше');
    expect(authCode('email-already-in-use'), 'email-in-use');
    expect(authCode('network-request-failed'), 'network');
    expect(const AuthException('user-disabled').message, 'Не вдалося увійти');
  });
}
