import 'package:flutter/foundation.dart';

import '../models/pantry_item.dart';
import 'pantry_storage.dart';

/// Holds the list of items while the app runs.
/// Every change is saved to the phone and then notifyListeners() tells the
/// screens that listen to this store to rebuild.
class PantryStore extends ChangeNotifier {
  PantryStore(this._storage);

  final PantryStorage _storage;
  List<PantryItem> _items = [];

  /// Read-only view of the items (not sorted; the list screen sorts them).
  List<PantryItem> get items => List.unmodifiable(_items);

  /// Finds an item by id, or returns null if it was deleted.
  PantryItem? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Loads the saved items when the app starts.
  Future<void> load() async {
    _items = await _storage.load();
    notifyListeners();
  }

  Future<void> add(PantryItem item) async {
    _items = [..._items, item];
    await _saveAndNotify();
  }

  /// Replaces the item that has the same id.
  Future<void> update(PantryItem updated) async {
    _items = [
      for (final item in _items) item.id == updated.id ? updated : item,
    ];
    await _saveAndNotify();
  }

  Future<void> delete(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    await _saveAndNotify();
  }

  Future<void> _saveAndNotify() async {
    notifyListeners();
    await _storage.save(_items);
  }
}
