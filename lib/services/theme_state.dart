// services/theme_state.dart
// Manages the active theme profile and the list of all saved themes.
// Widgets watch this provider to get current colors.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/theme_profile.dart';

class ThemeState extends ChangeNotifier {
  List<ThemeProfile> _profiles = [];
  ThemeProfile _active = BuiltInThemes.matrixGreen;

  static const String _profilesKey   = 'theme_profiles';
  static const String _activeIdKey   = 'active_theme_id';

  ThemeProfile get active => _active;
  List<ThemeProfile> get profiles => List.unmodifiable(_profiles);

  // ── Convenient color getters (use these in widgets) ───────────────────────

  Color get appBackground     => _active.appBackground;
  Color get appSurface        => _active.appSurface;
  Color get appSurfaceVariant => _active.appSurfaceVariant;
  Color get appBorder         => _active.appBorder;
  Color get appPrimary        => _active.appPrimary;
  Color get appPrimaryFaint   => _active.appPrimaryFaint;
  Color get appInputText      => _active.appInputText;
  Color get appLabelText      => _active.appLabelText;
  Color get appIconColor      => _active.appIconColor;
  Color get terminalBackground => _active.terminalBackground;
  Color get terminalText      => _active.terminalText;
  Color get terminalSentText  => _active.terminalSentText;
  Color get terminalSystemText=> _active.terminalSystemText;
  Color get terminalErrorText => _active.terminalErrorText;
  double get terminalFontSize => _active.terminalFontSize;

  // Fixed colors that never change with theme
  Color get statusConnected    => const Color(0xFF00FF41);
  Color get statusConnecting   => const Color(0xFFFFAA00);
  Color get statusDisconnected => const Color(0xFF666666);
  Color get statusError        => const Color(0xFFFF4444);
  Color get errorText          => const Color(0xFFFF4444);

  // ── Init ──────────────────────────────────────────────────────────────────

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Load saved custom profiles
    final rawList = prefs.getStringList(_profilesKey) ?? [];
    _profiles = [
      ...BuiltInThemes.all, // Always include built-ins
      ...rawList.map((s) => ThemeProfile.fromJsonString(s)),
    ];

    // Load active theme id and find matching profile
    final activeId = prefs.getString(_activeIdKey) ?? BuiltInThemes.matrixGreen.id;
    _active = _profiles.firstWhere(
          (p) => p.id == activeId,
      orElse: () => BuiltInThemes.matrixGreen,
    );

    notifyListeners();
  }

  // ── Activate ──────────────────────────────────────────────────────────────

  Future<void> setActive(ThemeProfile profile) async {
    _active = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeIdKey, profile.id);
    notifyListeners();
  }

  // ── Save / Update ─────────────────────────────────────────────────────────

  Future<void> saveProfile(ThemeProfile profile) async {
    // Replace if exists, otherwise add
    final idx = _profiles.indexWhere((p) => p.id == profile.id);
    if (idx >= 0) {
      _profiles[idx] = profile;
    } else {
      _profiles.add(profile);
    }
    // If this is the active one, update active too
    if (_active.id == profile.id) {
      _active = profile;
    }
    await _persistCustomProfiles();
    notifyListeners();
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  Future<void> deleteProfile(String id) async {
    // Cannot delete built-in themes
    final profile = _profiles.firstWhere((p) => p.id == id);
    if (profile.isBuiltIn) return;

    _profiles.removeWhere((p) => p.id == id);

    // If deleted profile was active, fall back to matrix green
    if (_active.id == id) {
      await setActive(BuiltInThemes.matrixGreen);
    }
    await _persistCustomProfiles();
    notifyListeners();
  }

  // ── Persist only custom (non built-in) profiles ───────────────────────────

  Future<void> _persistCustomProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final custom = _profiles.where((p) => !p.isBuiltIn).toList();
    await prefs.setStringList(
      _profilesKey,
      custom.map((p) => p.toJsonString()).toList(),
    );
  }

  // ── Build MaterialApp ThemeData from active profile ───────────────────────

  ThemeData buildMaterialTheme() {
    final t = _active;
    final isDark = _isColorDark(t.appBackground);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: t.appBackground,
      colorScheme: isDark
          ? ColorScheme.dark(
        primary: t.appPrimary,
        surface: t.appSurface,
        error: t.terminalErrorText,
      )
          : ColorScheme.light(
        primary: t.appPrimary,
        surface: t.appSurface,
        error: t.terminalErrorText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.appSurface,
        foregroundColor: t.appPrimary,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: t.appPrimary),
        titleTextStyle: TextStyle(
          color: t.appPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
      ),
      cardTheme: CardThemeData(
        color: t.appSurfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: t.appBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.appSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: t.appBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: t.appBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: t.appPrimary, width: 1.5),
        ),
        labelStyle: TextStyle(color: t.appLabelText),
        hintStyle: TextStyle(color: t.appLabelText),
        prefixIconColor: t.appIconColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.appPrimaryFaint,
          foregroundColor: t.appPrimary,
          side: BorderSide(color: t.appPrimary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: t.appPrimary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? t.appPrimary : t.appIconColor,
        ),
        trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
              ? t.appPrimary.withAlpha(80)
              : t.appBorder,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: t.appPrimary,
        inactiveTrackColor: t.appBorder,
        thumbColor: t.appPrimary,
      ),
      dividerColor: t.appBorder,
      iconTheme: IconThemeData(color: t.appIconColor),
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: t.appInputText),
        bodySmall: TextStyle(color: t.appLabelText),
      ),
    );
  }

  bool _isColorDark(Color c) {
    return c.computeLuminance() < 0.5;
  }
}
