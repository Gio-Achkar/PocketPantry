import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/models/pantry_item.dart';

void main() {
  test('an item survives a JSON round trip', () {
    final item = PantryItem(
      id: '1',
      name: 'Nutella',
      expiryDate: DateTime(2026, 12, 9),
      price: 4.25,
      barcode: '3017624010701',
    );

    final copy = PantryItem.fromJson(item.toJson());

    expect(copy.id, '1');
    expect(copy.name, 'Nutella');
    expect(copy.expiryDate, DateTime(2026, 12, 9));
    expect(copy.price, 4.25);
    expect(copy.barcode, '3017624010701');
    expect(item.toJson()['expiryDate'], '2026-12-09');
  });

  test('a whole-number price read from JSON becomes a double', () {
    final copy = PantryItem.fromJson({
      'id': '2',
      'name': 'Rice',
      'expiryDate': '2027-01-05',
      'price': 3,
      'barcode': null,
    });

    expect(copy.price, 3.0);
    expect(copy.barcode, isNull);
  });
}
