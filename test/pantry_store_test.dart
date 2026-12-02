import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/data/pantry_storage.dart';
import 'package:pocket_pantry/data/pantry_store.dart';
import 'package:pocket_pantry/models/pantry_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    // Start every test with empty, in-memory shared_preferences.
    SharedPreferences.setMockInitialValues({});
  });

  PantryItem milk() => PantryItem(
        id: 'm1',
        name: 'Milk',
        expiryDate: DateTime(2026, 12, 5),
        price: 1.5,
      );

  test('items are still there after the app restarts', () async {
    final store = PantryStore(PantryStorage());
    await store.load();
    await store.add(milk());

    // A new store reads the same storage, like the app opening again.
    final reopened = PantryStore(PantryStorage());
    await reopened.load();

    expect(reopened.items.length, 1);
    expect(reopened.items.first.name, 'Milk');
    expect(reopened.items.first.price, 1.5);
  });

  test('update and delete are saved too', () async {
    final store = PantryStore(PantryStorage());
    await store.load();
    await store.add(milk());
    await store.update(PantryItem(
      id: 'm1',
      name: 'Oat milk',
      expiryDate: DateTime(2026, 12, 8),
      price: 2,
    ));

    var reopened = PantryStore(PantryStorage());
    await reopened.load();
    expect(reopened.findById('m1')?.name, 'Oat milk');

    await store.delete('m1');
    reopened = PantryStore(PantryStorage());
    await reopened.load();
    expect(reopened.items, isEmpty);
  });
}
