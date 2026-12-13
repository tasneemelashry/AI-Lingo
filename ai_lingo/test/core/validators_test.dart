import 'package:ai_lingo/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.name', () {
    test('rejects null, empty and blank values', () {
      expect(Validators.name(null), 'Enter your first name');
      expect(Validators.name(''), 'Enter your first name');
      expect(Validators.name('   '), 'Enter your first name');
    });

    test('accepts a normal name', () {
      expect(Validators.name('Tasneem'), isNull);
      expect(Validators.name('  Nour  '), isNull);
    });
  });

  group('Validators.emailValidation', () {
    for (final value in [
      'a@b.com',
      ' a@b.com ',
      'first.last@mail.example.org',
    ]) {
      test('accepts "$value"', () {
        expect(Validators.emailValidation(value), isNull);
      });
    }

    for (final value in [
      null,
      '',
      'plain',
      'a@b',
      'a@b.',
      '@b.com',
      'a@.com',
      'user@@x.com',
      'user name@x.com',
    ]) {
      test('rejects "$value"', () {
        expect(Validators.emailValidation(value), 'Enter a valid email');
      });
    }
  });

  group('Validators.newPassword', () {
    test('rejects null and short passwords', () {
      expect(Validators.newPassword(null), 'Use at least 8 characters');
      expect(Validators.newPassword('abc1234'), 'Use at least 8 characters');
    });

    test('rejects passwords without a digit or without a letter', () {
      expect(Validators.newPassword('abcdefgh'), 'Use letters and numbers');
      expect(Validators.newPassword('12345678'), 'Use letters and numbers');
    });

    test(
      'accepts a password of exactly 8 characters with letters and digits',
      () {
        expect(Validators.newPassword('abcdefg1'), isNull);
      },
    );

    test('accepts a longer mixed password', () {
      expect(Validators.newPassword('Learn English 2026'), isNull);
    });
  });

  group('Validators.existingPassword', () {
    test('rejects null and empty', () {
      expect(Validators.existingPassword(null), 'Enter your password');
      expect(Validators.existingPassword(''), 'Enter your password');
    });

    test('accepts any non-empty value', () {
      expect(Validators.existingPassword('x'), isNull);
    });
  });
}
