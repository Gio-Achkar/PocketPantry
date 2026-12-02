import 'package:flutter/material.dart';

import 'data/pantry_storage.dart';
import 'data/pantry_store.dart';
import 'screens/pantry_list_screen.dart';
import 'theme.dart';

Future<void> main() async {
  // Needed because a plugin (shared_preferences) is used before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Load the saved items once, before the first screen is shown.
  final store = PantryStore(PantryStorage());
  await store.load();

  runApp(PocketPantryApp(store: store));
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key, required this.store});

  final PantryStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: PantryListScreen(store: store),
    );
  }
}
