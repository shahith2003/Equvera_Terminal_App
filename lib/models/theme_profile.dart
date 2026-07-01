// models/theme_profile.dart
// Defines a complete visual theme profile for the app.
// Every color and font size the user can customize is stored here.

import 'dart:convert';
import 'package:flutter/material.dart';

/// A named theme profile containing all customizable colors and font settings.
class ThemeProfile {
  final String id;
  final String name;
  final bool isBuiltIn; // Built-in themes cannot be deleted

  // ── App UI colors ──────────────────────────────────────────────────────────
  final Color appBackground;    // Main scaffold background
  final Color appSurface;       // AppBar / bottom bar background
  final Color appSurfaceVariant;// Card / panel background
  final Color appBorder;        // Card borders and dividers
  final Color appPrimary;       // Accent color (buttons, icons, headings)
  final Color appPrimaryFaint;  // Very dim accent (button backgrounds)
  final Color appInputText;     // General body/input text color
  final Color appLabelText;     // Dimmed label / hint text
  final Color appIconColor;     // Inactive icon color

  // ── Terminal colors ────────────────────────────────────────────────────────
  final Color terminalBackground; // Terminal area background
  final Color terminalText;       // Received server text
  final Color terminalSentText;   // Commands typed by user
  final Color terminalSystemText; // System / status messages
  final Color terminalErrorText;  // Error messages

  // ── Font ──────────────────────────────────────────────────────────────────
  final double terminalFontSize;

  const ThemeProfile({
    required this.id,
    required this.name,
    this.isBuiltIn = false,
    required this.appBackground,
    required this.appSurface,
    required this.appSurfaceVariant,
    required this.appBorder,
    required this.appPrimary,
    required this.appPrimaryFaint,
    required this.appInputText,
    required this.appLabelText,
    required this.appIconColor,
    required this.terminalBackground,
    required this.terminalText,
    required this.terminalSentText,
    required this.terminalSystemText,
    required this.terminalErrorText,
    this.terminalFontSize = 13.0,
  });

  ThemeProfile copyWith({
    String? id,
    String? name,
    bool? isBuiltIn,
    Color? appBackground,
    Color? appSurface,
    Color? appSurfaceVariant,
    Color? appBorder,
    Color? appPrimary,
    Color? appPrimaryFaint,
    Color? appInputText,
    Color? appLabelText,
    Color? appIconColor,
    Color? terminalBackground,
    Color? terminalText,
    Color? terminalSentText,
    Color? terminalSystemText,
    Color? terminalErrorText,
    double? terminalFontSize,
  }) {
    return ThemeProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      appBackground: appBackground ?? this.appBackground,
      appSurface: appSurface ?? this.appSurface,
      appSurfaceVariant: appSurfaceVariant ?? this.appSurfaceVariant,
      appBorder: appBorder ?? this.appBorder,
      appPrimary: appPrimary ?? this.appPrimary,
      appPrimaryFaint: appPrimaryFaint ?? this.appPrimaryFaint,
      appInputText: appInputText ?? this.appInputText,
      appLabelText: appLabelText ?? this.appLabelText,
      appIconColor: appIconColor ?? this.appIconColor,
      terminalBackground: terminalBackground ?? this.terminalBackground,
      terminalText: terminalText ?? this.terminalText,
      terminalSentText: terminalSentText ?? this.terminalSentText,
      terminalSystemText: terminalSystemText ?? this.terminalSystemText,
      terminalErrorText: terminalErrorText ?? this.terminalErrorText,
      terminalFontSize: terminalFontSize ?? this.terminalFontSize,
    );
  }

  // ── Serialization ──────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isBuiltIn': isBuiltIn,
    'appBackground': appBackground.toARGB32(),
    'appSurface': appSurface.toARGB32(),
    'appSurfaceVariant': appSurfaceVariant.toARGB32(),
    'appBorder': appBorder.toARGB32(),
    'appPrimary': appPrimary.toARGB32(),
    'appPrimaryFaint': appPrimaryFaint.toARGB32(),
    'appInputText': appInputText.toARGB32(),
    'appLabelText': appLabelText.toARGB32(),
    'appIconColor': appIconColor.toARGB32(),
    'terminalBackground': terminalBackground.toARGB32(),
    'terminalText': terminalText.toARGB32(),
    'terminalSentText': terminalSentText.toARGB32(),
    'terminalSystemText': terminalSystemText.toARGB32(),
    'terminalErrorText': terminalErrorText.toARGB32(),
    'terminalFontSize': terminalFontSize,
  };

  factory ThemeProfile.fromJson(Map<String, dynamic> j) => ThemeProfile(
    id: j['id'] as String,
    name: j['name'] as String,
    isBuiltIn: j['isBuiltIn'] as bool? ?? false,
    appBackground: Color(j['appBackground'] as int),
    appSurface: Color(j['appSurface'] as int),
    appSurfaceVariant: Color(j['appSurfaceVariant'] as int),
    appBorder: Color(j['appBorder'] as int),
    appPrimary: Color(j['appPrimary'] as int),
    appPrimaryFaint: Color(j['appPrimaryFaint'] as int),
    appInputText: Color(j['appInputText'] as int),
    appLabelText: Color(j['appLabelText'] as int),
    appIconColor: Color(j['appIconColor'] as int),
    terminalBackground: Color(j['terminalBackground'] as int),
    terminalText: Color(j['terminalText'] as int),
    terminalSentText: Color(j['terminalSentText'] as int),
    terminalSystemText: Color(j['terminalSystemText'] as int),
    terminalErrorText: Color(j['terminalErrorText'] as int),
    terminalFontSize: (j['terminalFontSize'] as num?)?.toDouble() ?? 13.0,
  );

  String toJsonString() => jsonEncode(toJson());
  factory ThemeProfile.fromJsonString(String s) =>
      ThemeProfile.fromJson(jsonDecode(s) as Map<String, dynamic>);
}

// ── Built-in preset themes ────────────────────────────────────────────────────

class BuiltInThemes {
  static const ThemeProfile matrixGreen = ThemeProfile(
    id: 'builtin_matrix',
    name: 'Matrix Green',
    isBuiltIn: true,
    appBackground:     Color(0xFF0A0E0A),
    appSurface:        Color(0xFF111811),
    appSurfaceVariant: Color(0xFF1A211A),
    appBorder:         Color(0xFF2A3A2A),
    appPrimary:        Color(0xFF00FF41),
    appPrimaryFaint:   Color(0xFF004010),
    appInputText:      Color(0xFFE0FFE0),
    appLabelText:      Color(0xFF7A9A7A),
    appIconColor:      Color(0xFF4A7A4A),
    terminalBackground:Color(0xFF0A0E0A),
    terminalText:      Color(0xFF00E536),
    terminalSentText:  Color(0xFF00BFFF),
    terminalSystemText:Color(0xFFFFAA00),
    terminalErrorText: Color(0xFFFF4444),
    terminalFontSize:  13.0,
  );

  static const ThemeProfile amberRetro = ThemeProfile(
    id: 'builtin_amber',
    name: 'Amber Retro',
    isBuiltIn: true,
    appBackground:     Color(0xFF0E0A00),
    appSurface:        Color(0xFF1A1400),
    appSurfaceVariant: Color(0xFF221C00),
    appBorder:         Color(0xFF3A2E00),
    appPrimary:        Color(0xFFFFAA00),
    appPrimaryFaint:   Color(0xFF3A2500),
    appInputText:      Color(0xFFFFF0CC),
    appLabelText:      Color(0xFF9A7A40),
    appIconColor:      Color(0xFF7A5A20),
    terminalBackground:Color(0xFF0E0A00),
    terminalText:      Color(0xFFFFAA00),
    terminalSentText:  Color(0xFFFFDD77),
    terminalSystemText:Color(0xFF00CCAA),
    terminalErrorText: Color(0xFFFF4444),
    terminalFontSize:  13.0,
  );

  static const ThemeProfile iceBlue = ThemeProfile(
    id: 'builtin_ice',
    name: 'Ice Blue',
    isBuiltIn: true,
    appBackground:     Color(0xFF020A10),
    appSurface:        Color(0xFF071420),
    appSurfaceVariant: Color(0xFF0D1E2E),
    appBorder:         Color(0xFF1A3A50),
    appPrimary:        Color(0xFF00CFFF),
    appPrimaryFaint:   Color(0xFF003040),
    appInputText:      Color(0xFFCCF0FF),
    appLabelText:      Color(0xFF507A90),
    appIconColor:      Color(0xFF305060),
    terminalBackground:Color(0xFF020A10),
    terminalText:      Color(0xFF00CFFF),
    terminalSentText:  Color(0xFF88FFCC),
    terminalSystemText:Color(0xFFFFAA00),
    terminalErrorText: Color(0xFFFF4444),
    terminalFontSize:  13.0,
  );

  static const ThemeProfile whiteLight = ThemeProfile(
    id: 'builtin_light',
    name: 'White Light',
    isBuiltIn: true,
    appBackground:     Color(0xFFF4F6F4),
    appSurface:        Color(0xFFFFFFFF),
    appSurfaceVariant: Color(0xFFEAF0EA),
    appBorder:         Color(0xFFCCD8CC),
    appPrimary:        Color(0xFF1A6B1A),
    appPrimaryFaint:   Color(0xFFDDF0DD),
    appInputText:      Color(0xFF1A1A1A),
    appLabelText:      Color(0xFF557755),
    appIconColor:      Color(0xFF779977),
    terminalBackground:Color(0xFF1A1A1A),
    terminalText:      Color(0xFF00CC33),
    terminalSentText:  Color(0xFF00AAFF),
    terminalSystemText:Color(0xFFFFAA00),
    terminalErrorText: Color(0xFFFF4444),
    terminalFontSize:  13.0,
  );

  static const ThemeProfile bloodRed = ThemeProfile(
    id: 'builtin_red',
    name: 'Blood Red',
    isBuiltIn: true,
    appBackground:     Color(0xFF0E0000),
    appSurface:        Color(0xFF1A0000),
    appSurfaceVariant: Color(0xFF220000),
    appBorder:         Color(0xFF3A0A0A),
    appPrimary:        Color(0xFFFF2222),
    appPrimaryFaint:   Color(0xFF3A0000),
    appInputText:      Color(0xFFFFCCCC),
    appLabelText:      Color(0xFF9A4444),
    appIconColor:      Color(0xFF7A2222),
    terminalBackground:Color(0xFF0E0000),
    terminalText:      Color(0xFFFF3333),
    terminalSentText:  Color(0xFFFF8888),
    terminalSystemText:Color(0xFFFFAA00),
    terminalErrorText: Color(0xFFFF0000),
    terminalFontSize:  13.0,
  );

  /// All built-in themes in display order.
  static List<ThemeProfile> get all => [
    matrixGreen,
    amberRetro,
    iceBlue,
    whiteLight,
    bloodRed,
  ];
}
