// utils/app_theme.dart
// Legacy file kept for reference only.
// All colors are now managed by ThemeState + ThemeProfile.
// AppColors constants below are only used by theme_state.dart internally.

import 'package:flutter/material.dart';

/// Static fallback colors — not used directly in widgets anymore.
/// Widgets read colors from context.watch<ThemeState>() instead.
class AppColors {
  static const Color errorText       = Color(0xFFFF4444);
  static const Color statusConnected    = Color(0xFF00FF41);
  static const Color statusConnecting   = Color(0xFFFFAA00);
  static const Color statusDisconnected = Color(0xFF666666);
  static const Color statusError        = Color(0xFFFF4444);
}
