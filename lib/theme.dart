import 'package:flutter/material.dart';

import 'logic/expiry_rules.dart';

/// The brand color. Material 3 builds the whole color scheme from it.
const Color brandSeed = Colors.teal;

/// Fixed status colors, the same in light and dark mode:
/// Expired = red, Soon = orange, OK = green.
Color statusColor(ExpiryStatus status) {
  switch (status) {
    case ExpiryStatus.expired:
      return const Color(0xFFD32F2F);
    case ExpiryStatus.soon:
      return const Color(0xFFEF6C00);
    case ExpiryStatus.ok:
      return const Color(0xFF2E7D32);
  }
}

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
