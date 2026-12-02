import 'package:flutter/material.dart';

import 'logic/expiry_rules.dart';

/// The brand color. Material 3 builds the whole color scheme from it.
const Color brandSeed = Colors.teal;

/// Slightly off-white page background, so the tinted cards stand out.
const Color pageBackground = Color(0xFFF6F8F8);

/// Fixed status colors: Expired = red, Soon = orange, OK = green.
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

/// The app's single (light) theme.
ThemeData buildTheme() {
  final colorScheme = ColorScheme.fromSeed(seedColor: brandSeed);
  final primary = colorScheme.primary;

  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: pageBackground,
    // Teal header with white text on every screen.
    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      foregroundColor: colorScheme.onPrimary,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: colorScheme.onPrimary,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    ),
    // Cards: a very light teal tint (7% of the brand color over white)
    // with a thin teal border.
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Color.alphaBlend(primary.withValues(alpha: 0.07), Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: primary.withValues(alpha: 0.18)),
      ),
    ),
    // White input fields on the off-white page.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
