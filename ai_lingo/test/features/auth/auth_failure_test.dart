import 'package:ai_lingo/features/auth/data/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authErrorMessage', () {
    const expected = {
      'invalid-credential': 'Email or password is incorrect.',
      'wrong-password': 'Email or password is incorrect.',
      'user-not-found': 'Email or password is incorrect.',
      'email-already-in-use':
          'This email already has an account. Try signing in.',
      'weak-password': 'Use at least 8 characters with letters and numbers.',
      'invalid-email': 'Enter a valid email.',
      'user-disabled': 'This account has been disabled.',
      'too-many-requests': 'Too many attempts. Try again in a few minutes.',
      'network-request-failed': "You're offline. Connect to continue.",
    };

    expected.forEach((code, message) {
      test('maps $code', () {
        expect(authErrorMessage(code), message);
      });
    });

    test('falls back to a generic message for unknown codes', () {
      expect(
        authErrorMessage('something-new'),
        'Something went wrong. Please try again.',
      );
    });

    test('does not reveal whether an email is registered', () {
      expect(
        authErrorMessage('wrong-password'),
        authErrorMessage('user-not-found'),
      );
    });
  });
}
