import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pantry_item.dart';

/// Saves the items on the phone with shared_preferences.
/// All items are stored together as one JSON text under one key, so they are
/// still there after the app is closed and opened again.
class PantryStorage {
  static const _key = 'pantry_items';

  Future<List<PantryItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];

    final list = jsonDecode(text) as List<dynamic>;
    return list
        .map((json) => PantryItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<PantryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
