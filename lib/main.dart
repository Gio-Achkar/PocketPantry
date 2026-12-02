import 'package:flutter/material.dart';

import 'theme.dart';

void main() {
  runApp(const PocketPantryApp());
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      // Follow the phone's light/dark setting.
      themeMode: ThemeMode.system,
      home: Scaffold(
        appBar: AppBar(title: const Text('PocketPantry')),
        body: const Center(child: Text('Your pantry is empty')),
      ),
    );
  }
}
