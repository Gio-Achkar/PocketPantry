import 'package:flutter/material.dart';

/// The brand color. Material 3 builds the whole color scheme from it.
const Color brandSeed = Colors.teal;

/// Builds the light or dark theme of the app from the same brand color.
ThemeData buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: brandSeed,
    brightness: brightness,
  );

  return ThemeData(
    colorScheme: colorScheme,
    appBarTheme: const AppBarTheme(centerTitle: false),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
