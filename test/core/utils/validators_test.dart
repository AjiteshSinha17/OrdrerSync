import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/core/utils/validators.dart';

void main() {
  group('Email validation', () {
    test('accepts a standard email and a plus-address', () {
      expect(Validators.isValidEmail('user@example.com'), isTrue);
      expect(Validators.isValidEmail('user+orders@example.com'), isTrue);
    });

    test('rejects missing or malformed addresses', () {
      for (final value in [null, '', '   ', 'user', 'user@', 'user@domain']) {
        expect(Validators.isValidEmail(value), isFalse, reason: '$value');
      }
    });
  });

  group('Phone validation', () {
    test('accepts local and formatted international numbers', () {
      expect(Validators.isValidPhone('9876543210'), isTrue);
      expect(Validators.isValidPhone('+91 (98765) 43210'), isTrue);
      expect(Validators.isValidPhone('98765-43210'), isTrue);
    });

    test('rejects missing, short, long and alphabetic numbers', () {
      for (final value in [
        null,
        '',
        '   ',
        '123456789',
        '123456789012345',
        '98765abc10',
      ]) {
        expect(Validators.isValidPhone(value), isFalse, reason: '$value');
      }
    });
  });

  test('required text rejects whitespace-only input', () {
    expect(Validators.isNotEmpty(null), isFalse);
    expect(Validators.isNotEmpty(''), isFalse);
    expect(Validators.isNotEmpty('   '), isFalse);
    expect(Validators.isNotEmpty(' order '), isTrue);
  });
}
