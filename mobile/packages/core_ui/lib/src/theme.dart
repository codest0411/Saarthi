import 'package:flutter/material.dart';

/// Custom non-default Saarthi color system ("Sunlit Ivory & Obsidian Cockpit").
class SaarthiColors {
  static const Color marigold = Color(0xFFFF8C24);
  static const Color marigoldGlow = Color(0xFFFFB347);
  static const Color deepCopper = Color(0xFFC25E00);

  static const Color electricTeal = Color(0xFF14B8A6);
  static const Color mintTeal = Color(0xFF2DD4BF);

  // Dark Cockpit Palette
  static const Color obsidianBg = Color(0xFF0B101B);
  static const Color navySurface = Color(0xFF131B2E);
  static const Color navyElevated = Color(0xFF1A2540);
  static const Color navyBorder = Color(0xFF263554);
  static const Color chalkText = Color(0xFFF4F7FB);
  static const Color slateMuted = Color(0xFF94A3B8);

  // Light Daylight Palette
  static const Color ivoryBg = Color(0xFFFAF6F0);
  static const Color alabasterCard = Color(0xFFFFFFFF);
  static const Color warmSandBorder = Color(0xFFE7DEC8);
  static const Color charcoalInk = Color(0xFF141A23);
  static const Color warmMuted = Color(0xFF5B6475);

  // Semantic Telemetry Colors
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color crimson = Color(0xFFF43F5E);
}

/// Material 3 driver-first theme tuned for high contrast in bright sunlight and night shifts.
class SaarthiTheme {
  static const Color saffronPrimary = SaarthiColors.marigold;
  static const Color tealSecondary = SaarthiColors.electricTeal;
  static const Color dangerRed = SaarthiColors.crimson;
  static const Color warningAmber = SaarthiColors.amber;
  static const Color healthyGreen = SaarthiColors.emerald;

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: SaarthiColors.deepCopper,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFFEAD5),
      onPrimaryContainer: Color(0xFF3E1C00),
      secondary: SaarthiColors.electricTeal,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFCCFBF1),
      onSecondaryContainer: Color(0xFF042F2E),
      tertiary: Color(0xFF2563EB),
      onTertiary: Colors.white,
      error: SaarthiColors.crimson,
      onError: Colors.white,
      surface: SaarthiColors.alabasterCard,
      onSurface: SaarthiColors.charcoalInk,
      surfaceContainerHighest: Color(0xFFF1EAE0),
      onSurfaceVariant: SaarthiColors.warmMuted,
      outline: SaarthiColors.warmSandBorder,
    );
    return _baseTheme(
      scheme: scheme,
      scaffoldBg: SaarthiColors.ivoryBg,
      cardBorderColor: SaarthiColors.warmSandBorder,
      navBg: const Color(0xFFFFFCF7),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: SaarthiColors.marigold,
      onPrimary: Color(0xFF1E0D00),
      primaryContainer: Color(0xFF452200),
      onPrimaryContainer: Color(0xFFFFD9B8),
      secondary: SaarthiColors.mintTeal,
      onSecondary: Color(0xFF00201C),
      secondaryContainer: Color(0xFF0F3D39),
      onSecondaryContainer: Color(0xFF99F6E4),
      tertiary: Color(0xFF60A5FA),
      onTertiary: Color(0xFF0B1F44),
      error: SaarthiColors.crimson,
      onError: Colors.white,
      surface: SaarthiColors.navySurface,
      onSurface: SaarthiColors.chalkText,
      surfaceContainerHighest: SaarthiColors.navyElevated,
      onSurfaceVariant: SaarthiColors.slateMuted,
      outline: SaarthiColors.navyBorder,
    );
    return _baseTheme(
      scheme: scheme,
      scaffoldBg: SaarthiColors.obsidianBg,
      cardBorderColor: SaarthiColors.navyBorder,
      navBg: SaarthiColors.navySurface,
    );
  }

  static ThemeData _baseTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color cardBorderColor,
    required Color navBg,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cardBorderColor, width: 1.1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBg,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(
            color: active ? scheme.primary : scheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: cardBorderColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cardBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cardBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(96, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(120, 52),
          side: BorderSide(color: cardBorderColor, width: 1.2),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.2),
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontSize: 16, height: 1.4),
      ),
    );
  }
}
