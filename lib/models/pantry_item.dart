/// One food item in the pantry.
class PantryItem {
  /// Unique id, used to find the item again when editing or deleting.
  final String id;
  final String name;

  /// Only the date part matters (the time of day is ignored).
  final DateTime expiryDate;

  /// My extra field (rule C): a price >= 0, in USD.
  final double price;

  /// Optional barcode, filled when the user types one in the form.
  final String? barcode;

  const PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.price,
    this.barcode,
  });

  /// Converts the item to a map so it can be saved as JSON.
  /// The date is saved as "yyyy-MM-dd" so no time or time zone is stored.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiryDate': _dateToString(expiryDate),
        'price': price,
        'barcode': barcode,
      };

  /// Rebuilds an item from a map read from JSON.
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiryDate: DateTime.parse(json['expiryDate'] as String),
        price: (json['price'] as num).toDouble(),
        barcode: json['barcode'] as String?,
      );

  static String _dateToString(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
