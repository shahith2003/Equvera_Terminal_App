// utils/app_theme.dart
// Defines all colors, text styles, and theme data for the app.
// Industrial dark terminal aesthetic.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ─── DARK THEME ───────────────────────────────────────────────────────────────
  static const Color background      = Color(0xFF0A0E0A); // Near-black with green tint
  static const Color surface         = Color(0xFF111811); // Slightly lighter surface
  static const Color surfaceVariant  = Color(0xFF1A211A); // Card/panel background
  static const Color border          = Color(0xFF2A3A2A); // Subtle green borders
  static const Color primary         = Color(0xFF00FF41); // Matrix green (main accent)
  static const Color primaryDim      = Color(0xFF00C832); // Dimmer green
  static const Color primaryFaint    = Color(0xFF004010); // Very dim green (for hover)
  static const Color terminalText    = Color(0xFF00E536); // Terminal output text
  static const Color sentText        = Color(0xFF00BFFF); // User-sent command (cyan)
  static const Color systemText      = Color(0xFFFFAA00); // System messages (amber)
  static const Color errorText       = Color(0xFFFF4444); // Error messages (red)
  static const Color inputText       = Color(0xFFE0FFE0); // Input field text
  static const Color labelText       = Color(0xFF7A9A7A); // Dimmed label text
  static const Color iconColor       = Color(0xFF4A7A4A); // Inactive icons
  static const Color divider         = Color(0xFF1E2E1E);

  // ─── LIGHT THEME ──────────────────────────────────────────────────────────────
  static const Color lightBackground    = Color(0xFFF4F6F4);
  static const Color lightSurface       = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEAF0EA);
  static const Color lightBorder        = Color(0xFFCCD8CC);
  static const Color lightPrimary       = Color(0xFF1A6B1A);
  static const Color lightTerminalBg    = Color(0xFF1A1A1A);
  static const Color lightTerminalText  = Color(0xFF00CC33);

  // Status indicator colors
  static const Color statusConnected    = Color(0xFF00FF41);
  static const Color statusConnecting   = Color(0xFFFFAA00);
  static const Color statusDisconnected = Color(0xFF666666);
  static const Color statusError        = Color(0xFFFF4444);
}

class AppTheme {
  /// Build a ThemeData based on dark/light preference.
  static ThemeData buildTheme({bool dark = true}) {
    if (dark) return _darkTheme();
    return _lightTheme();
  }

  static ThemeData _darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.primaryDim,
        surface: AppColors.surface,
        error: AppColors.errorText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.rajdhani(
          color: AppColors.primary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppColors.labelText),
        hintStyle: const TextStyle(color: AppColors.labelText),
        prefixIconColor: AppColors.iconColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryFaint,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: GoogleFonts.rajdhani(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.iconColor),
      dividerColor: AppColors.divider,
      textTheme: GoogleFonts.rajdhaniTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyMedium: const TextStyle(color: AppColors.inputText),
      ),
    );
  }

  static ThemeData _lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimary,
        surface: AppColors.lightSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightSurface,
        foregroundColor: AppColors.lightPrimary,
        elevation: 0,
        titleTextStyle: GoogleFonts.rajdhani(
          color: AppColors.lightPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
    );
  }

  /// Monospace font for terminal text. Uses JetBrains Mono via Google Fonts.
  static TextStyle terminalStyle({
    double fontSize = 13,
    Color color = AppColors.terminalText,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      color: color,
      height: 1.4,
    );
  }

  /// Label style for connection form fields.
  static TextStyle labelStyle() => GoogleFonts.rajdhani(
    fontSize: 13,
    color: AppColors.labelText,
    letterSpacing: 1,
    fontWeight: FontWeight.w500,
  );

  /// Heading style used in section titles.
  static TextStyle headingStyle() => GoogleFonts.rajdhani(
    fontSize: 16,
    color: AppColors.primary,
    letterSpacing: 1.5,
    fontWeight: FontWeight.w600,
  );
}
