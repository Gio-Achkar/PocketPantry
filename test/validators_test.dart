import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/validators.dart';

void main() {
  group('Name', () {
    test('is required (spaces only do not count)', () {
      expect(validateName(''), 'Name is required');
      expect(validateName('   '), 'Name is required');
      expect(validateName(null), 'Name is required');
    });

    test('is at most 40 characters', () {
      expect(validateName('a' * 40), isNull);
      expect(validateName('a' * 41), 'Name must be at most 40 characters');
    });
  });

  group('Expiry date', () {
    final today = DateTime(2026, 12, 2);

    test('must be chosen', () {
      expect(validateExpiry(null, isAdding: true, today: today),
          'Choose an expiry date');
    });

    test('cannot be in the past when adding, today is allowed', () {
      expect(validateExpiry(DateTime(2026, 12, 1), isAdding: true, today: today),
          'The expiry date cannot be in the past');
      expect(validateExpiry(DateTime(2026, 12, 2), isAdding: true, today: today),
          isNull);
    });

    test('can be in the past when editing', () {
      expect(validateExpiry(DateTime(2026, 11, 20), isAdding: false, today: today),
          isNull);
    });
  });

  group('Price (rule C)', () {
    test('valid prices', () {
      for (final text in ['0', '3', '3.5', '3.50', '3,5', ' 12.99 ']) {
        expect(validatePrice(text), isNull, reason: text);
      }
    });

    test('is required', () {
      expect(validatePrice(''), 'Price is required');
    });

    test('must be a number', () {
      for (final text in ['abc', '3.', '.5', '1e3', '3.5.0']) {
        expect(validatePrice(text), 'Enter a valid number', reason: text);
      }
    });

    test('cannot be negative', () {
      expect(validatePrice('-1'), 'Price cannot be negative');
    });

    test('is at most 10000', () {
      expect(validatePrice('10000'), isNull);
      expect(validatePrice('10000.01'), 'Price must be at most 10000 USD');
    });

    test('has at most 2 decimals', () {
      expect(validatePrice('2.345'), 'Use at most 2 decimals');
    });

    test('a comma is read as a decimal point', () {
      expect(parsePrice('3,5'), 3.5);
    });
  });
}
