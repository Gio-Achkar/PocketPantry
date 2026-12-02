import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/expiry_rules.dart';
import 'package:pocket_pantry/models/pantry_item.dart';

void main() {
  // A fixed "today" so the tests give the same result on any day.
  final today = DateTime(2026, 12, 2);

  // Helper: an item that expires [days] days after today.
  PantryItem item(String name, int days) => PantryItem(
        id: name,
        name: name,
        expiryDate: today.add(Duration(days: days)),
        price: 1,
      );

  group('Status rule (threshold = 4 days)', () {
    test('-1 day left is Expired', () {
      expect(statusFor(-1), ExpiryStatus.expired);
    });

    test('0 days left (today) is Soon', () {
      expect(statusFor(0), ExpiryStatus.soon);
    });

    test('4 days left (the threshold) is Soon', () {
      expect(statusFor(soonThreshold), ExpiryStatus.soon);
      expect(statusFor(4), ExpiryStatus.soon);
    });

    test('5 days left (threshold + 1) is OK', () {
      expect(statusFor(soonThreshold + 1), ExpiryStatus.ok);
      expect(statusFor(5), ExpiryStatus.ok);
    });

    test('status of real dates goes through daysLeft', () {
      expect(statusFor(daysLeft(DateTime(2026, 12, 1), today)), ExpiryStatus.expired);
      expect(statusFor(daysLeft(DateTime(2026, 12, 2), today)), ExpiryStatus.soon);
      expect(statusFor(daysLeft(DateTime(2026, 12, 6), today)), ExpiryStatus.soon);
      expect(statusFor(daysLeft(DateTime(2026, 12, 7), today)), ExpiryStatus.ok);
    });
  });

  group('daysLeft', () {
    test('counts calendar days and ignores the time of day', () {
      final lateToday = DateTime(2026, 12, 2, 23, 59);
      final earlyTomorrow = DateTime(2026, 12, 3, 0, 1);
      expect(daysLeft(earlyTomorrow, lateToday), 1);
      expect(daysLeft(DateTime(2026, 12, 2, 8), lateToday), 0);
    });

    test('works across months and years', () {
      expect(daysLeft(DateTime(2027, 1, 1), today), 30);
      expect(daysLeft(DateTime(2026, 11, 30), today), -2);
    });
  });

  group('Sort rule (by expiry date)', () {
    test('fewest days left first', () {
      final sorted = sortItems([item('Milk', 10), item('Eggs', -2), item('Bread', 3)], today);
      expect(sorted.map((i) => i.name), ['Eggs', 'Bread', 'Milk']);
    });

    test('tie-break: same days left are sorted by name A-Z', () {
      final sorted = sortItems(
        [item('Yogurt', 2), item('apple', 2), item('Cheese', 2), item('Butter', -1)],
        today,
      );
      expect(sorted.map((i) => i.name), ['Butter', 'apple', 'Cheese', 'Yogurt']);
    });

    test('does not change the original list', () {
      final original = [item('B', 5), item('A', 1)];
      sortItems(original, today);
      expect(original.map((i) => i.name), ['B', 'A']);
    });
  });

  group('Display texts', () {
    test('days text', () {
      expect(daysText(3), 'in 3 days');
      expect(daysText(1), 'in 1 day');
      expect(daysText(0), 'today');
      expect(daysText(-1), '1 day ago');
      expect(daysText(-2), '2 days ago');
    });

    test('price has two decimals and the currency', () {
      expect(formatPrice(3.5), '3.50 USD');
      expect(formatPrice(0), '0.00 USD');
      expect(formatPrice(12.99), '12.99 USD');
    });
  });
}
