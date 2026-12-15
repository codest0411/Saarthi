import 'package:flutter/material.dart';

/// Material 3 driver-first theme tuned for high contrast in bright sunlight and night shifts.
class SaarthiTheme {
  static const Color saffronPrimary = Color(0xFFD97706);
  static const Color tealSecondary = Color(0xFF0F766E);
  static const Color dangerRed = Color(0xFFDC2626);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color healthyGreen = Color(0xFF15803D);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: saffronPrimary,
      primary: saffronPrimary,
      secondary: tealSecondary,
      brightness: Brightness.light,
    );
    return _baseTheme(scheme, const Color(0xFFF8FAFC));
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: saffronPrimary,
      primary: const Color(0xFFF59E0B),
      secondary: const Color(0xFF2DD4BF),
      brightness: Brightness.dark,
    );
    return _baseTheme(scheme, const Color(0xFF0F172A));
  }

  static ThemeData _baseTheme(ColorScheme scheme, Color scaffoldBg) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(120, 52),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 16, height: 1.35),
      ),
    );
  }
}
