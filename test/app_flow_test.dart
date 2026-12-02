import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/data/pantry_storage.dart';
import 'package:pocket_pantry/data/pantry_store.dart';
import 'package:pocket_pantry/main.dart';
import 'package:pocket_pantry/models/pantry_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PantryStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = PantryStore(PantryStorage());
    await store.load();
  });

  // The screens use the real "today", so dates are relative to now.
  PantryItem item(String id, String name, int daysFromToday) => PantryItem(
        id: id,
        name: name,
        expiryDate: DateTime.now().add(Duration(days: daysFromToday)),
        price: 2.5,
      );

  testWidgets('empty pantry shows the message and a count of 0', (tester) async {
    await tester.pumpWidget(PocketPantryApp(store: store));

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('list is sorted by expiry date and shows all row parts', (tester) async {
    await store.add(item('1', 'Milk', 10));
    await store.add(item('2', 'Bread', 2));
    await store.add(item('3', 'Eggs', -1));
    await tester.pumpWidget(PocketPantryApp(store: store));

    expect(find.text('PocketPantry (3)'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Soon'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('1 day ago'), findsOneWidget);
    expect(find.text('in 2 days'), findsOneWidget);
    expect(find.text('2.50 USD'), findsNWidgets(3));

    // Eggs (-1) is above Bread (2), which is above Milk (10).
    final eggsY = tester.getTopLeft(find.text('Eggs')).dy;
    final breadY = tester.getTopLeft(find.text('Bread')).dy;
    final milkY = tester.getTopLeft(find.text('Milk')).dy;
    expect(eggsY < breadY && breadY < milkY, isTrue);
  });

  testWidgets('saving an empty form shows the errors and saves nothing', (tester) async {
    await tester.pumpWidget(PocketPantryApp(store: store));

    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Choose an expiry date'), findsOneWidget);
    expect(find.text('Price is required'), findsOneWidget);
    expect(store.items, isEmpty);
  });

  testWidgets('a valid form adds the item and goes back to the list', (tester) async {
    await tester.pumpWidget(PocketPantryApp(store: store));
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    // Fill a valid form: name, today's date from the date picker, price.
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Rice');
    await tester.tap(find.widgetWithText(TextFormField, 'Expiry date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Price'), '2');

    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();

    // Back on the list with the new item.
    expect(store.items.length, 1);
    expect(store.items.first.name, 'Rice');
    expect(find.text('PocketPantry (1)'), findsOneWidget);
    expect(find.text('today'), findsOneWidget);
    expect(find.text('2.00 USD'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the item, Delete removes it', (tester) async {
    await store.add(item('1', 'Yogurt', 3));
    await tester.pumpWidget(PocketPantryApp(store: store));

    // Open the detail screen and press Delete.
    await tester.tap(find.text('Yogurt'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Yogurt?'), findsOneWidget);

    // Cancel: the item is still there.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.items.length, 1);

    // Delete in the dialog: the item is removed and we are back on the list.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(store.items, isEmpty);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });
}
