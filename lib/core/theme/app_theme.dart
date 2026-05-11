import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Simple premium palette: warm neutrals, deep ink accent, minimal surface tint.
class AppTheme {
  static ThemeData light({bool emergencyRed = false}) {
    final scheme = emergencyRed ? _lightEmergency() : _lightPremium();
    return _buildTheme(scheme, Brightness.light);
  }

  static ThemeData dark({bool emergencyRed = false}) {
    final scheme = emergencyRed ? _darkEmergency() : _darkPremium();
    return _buildTheme(scheme, Brightness.dark);
  }

  static ColorScheme _lightPremium() {
    const ink = Color(0xFF1C1917);
    const stone = Color(0xFF78716C);
    const surface = Color(0xFFFAFAF9);
    const surfaceDim = Color(0xFFF5F5F4);
    return ColorScheme(
      brightness: Brightness.light,
      primary: ink,
      onPrimary: Color(0xFFFAFAF9),
      primaryContainer: Color(0xFFE7E5E4),
      onPrimaryContainer: ink,
      secondary: stone,
      onSecondary: Color(0xFFFAFAF9),
      secondaryContainer: Color(0xFFE7E5E4),
      onSecondaryContainer: ink,
      tertiary: Color(0xFF57534E),
      onTertiary: Color(0xFFFAFAF9),
      tertiaryContainer: Color(0xFFE7E5E4),
      onTertiaryContainer: ink,
      error: Color(0xFFB91C1C),
      onError: Color(0xFFFFFAFA),
      errorContainer: Color(0xFFFFE4E4),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: surfaceDim,
      onSurfaceVariant: Color(0xFF57534E),
      outline: Color(0xFFD6D3D1),
      outlineVariant: Color(0xFFE7E5E4),
      shadow: Color(0x1A000000),
      scrim: Color(0x66000000),
      inverseSurface: ink,
      onInverseSurface: surface,
      inversePrimary: Color(0xFFD6D3D1),
      surfaceTint: Colors.transparent,
    );
  }

  static ColorScheme _darkPremium() {
    const ink = Color(0xFFFAFAF9);
    const surface = Color(0xFF121110);
    const surfaceHigh = Color(0xFF1C1917);
    return ColorScheme(
      brightness: Brightness.dark,
      primary: ink,
      onPrimary: Color(0xFF1C1917),
      primaryContainer: Color(0xFF292524),
      onPrimaryContainer: ink,
      secondary: Color(0xFFA8A29E),
      onSecondary: Color(0xFF1C1917),
      secondaryContainer: Color(0xFF292524),
      onSecondaryContainer: ink,
      tertiary: Color(0xFF78716C),
      onTertiary: ink,
      tertiaryContainer: Color(0xFF292524),
      onTertiaryContainer: ink,
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF7F1D1D),
      onErrorContainer: Color(0xFFFFE4E4),
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: surfaceHigh,
      onSurfaceVariant: Color(0xFFD6D3D1),
      outline: Color(0xFF44403C),
      outlineVariant: Color(0xFF292524),
      shadow: Color(0x66000000),
      scrim: Color(0x99000000),
      inverseSurface: ink,
      onInverseSurface: surface,
      inversePrimary: Color(0xFF44403C),
      surfaceTint: Colors.transparent,
    );
  }

  static ColorScheme _lightEmergency() {
    return _lightPremium().copyWith(
      primary: Color(0xFFB91C1C),
      onPrimary: Color(0xFFFFFAFA),
      primaryContainer: Color(0xFFFFE4E4),
      onPrimaryContainer: Color(0xFF7F1D1D),
    );
  }

  static ColorScheme _darkEmergency() {
    return _darkPremium().copyWith(
      primary: Color(0xFFFCA5A5),
      onPrimary: Color(0xFF450A0A),
      primaryContainer: Color(0xFF7F1D1D),
      onPrimaryContainer: Color(0xFFFFE4E4),
    );
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    Brightness brightness,
  ) {
    final baseText = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseText);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.35)),
        ),
      ),
    );
  }
}
