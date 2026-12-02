import 'expiry_rules.dart';

/// The longest name allowed.
const int maxNameLength = 40;

/// Form validators. Each returns an error message, or null when the value is valid.

String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Name is required';
  if (name.length > maxNameLength) {
    return 'Name must be at most $maxNameLength characters';
  }
  return null;
}

/// The expiry date must be chosen, and cannot be in the past when adding
/// (today is allowed). When editing, a past date is allowed.
String? validateExpiry(
  DateTime? date, {
  required bool isAdding,
  required DateTime today,
}) {
  if (date == null) return 'Choose an expiry date';
  if (isAdding && daysLeft(date, today) < 0) {
    return 'The expiry date cannot be in the past';
  }
  return null;
}

/// The highest price allowed. Far above any real pantry item, and it keeps
/// the price short enough to always fit in a list row.
const double maxPrice = 10000;

/// Digits, optionally followed by "." or "," and more digits, e.g. 3, 3.5, 3,50.
final _numberPattern = RegExp(r'^-?\d+([.,]\d+)?$');

/// Rule C (price): required, a number >= 0 (and at most [maxPrice]),
/// at most 2 decimals.
String? validatePrice(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Price is required';
  if (!_numberPattern.hasMatch(text)) return 'Enter a valid number';

  final price = parsePrice(text)!;
  if (price < 0) return 'Price cannot be negative';
  if (price > maxPrice) return 'Price must be at most 10000 USD';

  final parts = text.split(RegExp('[.,]'));
  if (parts.length == 2 && parts[1].length > 2) return 'Use at most 2 decimals';
  return null;
}

/// Converts the price text to a number. Accepts a comma as decimal separator.
double? parsePrice(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));
