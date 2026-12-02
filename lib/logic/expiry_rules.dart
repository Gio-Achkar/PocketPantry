import '../models/pantry_item.dart';

/// Rule A: from 0 to this many days left (both included) an item is "Soon".
/// My ID ends with 7 -> 4 days.
const int soonThreshold = 4;

/// The three statuses an item can have.
enum ExpiryStatus {
  expired('Expired'),
  soon('Soon'),
  ok('OK');

  const ExpiryStatus(this.label);

  /// The text shown in the status label.
  final String label;
}

/// Number of calendar days from [today] to [expiryDate].
/// Negative when the item has already expired, 0 when it expires today.
///
/// Only the year, month and day are used. They are compared as UTC dates so
/// a daylight-saving change (a 23 or 25 hour day) cannot shift the result.
int daysLeft(DateTime expiryDate, DateTime today) {
  final expiry = DateTime.utc(expiryDate.year, expiryDate.month, expiryDate.day);
  final now = DateTime.utc(today.year, today.month, today.day);
  return expiry.difference(now).inDays;
}

/// Rule 1 (status rule): Expired below 0, Soon from 0 to [soonThreshold],
/// OK above [soonThreshold].
ExpiryStatus statusFor(int daysLeft) {
  if (daysLeft < 0) return ExpiryStatus.expired;
  if (daysLeft <= soonThreshold) return ExpiryStatus.soon;
  return ExpiryStatus.ok;
}

/// Human text for the days left, e.g. "in 3 days", "today", "2 days ago".
String daysText(int daysLeft) {
  if (daysLeft == 0) return 'today';
  final count = daysLeft.abs();
  final unit = count == 1 ? 'day' : 'days';
  return daysLeft > 0 ? 'in $count $unit' : '$count $unit ago';
}

/// Rule B (sort order): by expiry date. Fewest days left first; items with
/// the same days left are sorted by name A–Z (ignoring upper/lower case).
/// Returns a new sorted list and leaves [items] unchanged.
List<PantryItem> sortItems(List<PantryItem> items, DateTime today) {
  final sorted = List<PantryItem>.of(items);
  sorted.sort((a, b) {
    final byDays = daysLeft(a.expiryDate, today)
        .compareTo(daysLeft(b.expiryDate, today));
    if (byDays != 0) return byDays;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}

/// Rule C display: two decimals and the currency, e.g. "3.50 USD".
String formatPrice(double price) => '${price.toStringAsFixed(2)} USD';
