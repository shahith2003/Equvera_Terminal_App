// models/app_settings.dart
// Stores user preferences like font size, theme, and timestamps.

/// Global application settings stored in SharedPreferences.
class AppSettings {
  final double fontSize;       // Terminal font size (8–24)
  final bool showTimestamps;   // Show timestamp on each terminal line
  final bool darkMode;         // Dark vs light theme
  final bool autoReconnect;    // Auto-reconnect on disconnect
  final int reconnectDelaySec; // Seconds between reconnect attempts

  const AppSettings({
    this.fontSize = 13.0,
    this.showTimestamps = false,
    this.darkMode = true,
    this.autoReconnect = false,
    this.reconnectDelaySec = 5,
  });

  AppSettings copyWith({
    double? fontSize,
    bool? showTimestamps,
    bool? darkMode,
    bool? autoReconnect,
    int? reconnectDelaySec,
  }) {
    return AppSettings(
      fontSize: fontSize ?? this.fontSize,
      showTimestamps: showTimestamps ?? this.showTimestamps,
      darkMode: darkMode ?? this.darkMode,
      autoReconnect: autoReconnect ?? this.autoReconnect,
      reconnectDelaySec: reconnectDelaySec ?? this.reconnectDelaySec,
    );
  }

  Map<String, dynamic> toJson() => {
    'fontSize': fontSize,
    'showTimestamps': showTimestamps,
    'darkMode': darkMode,
    'autoReconnect': autoReconnect,
    'reconnectDelaySec': reconnectDelaySec,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 13.0,
    showTimestamps: json['showTimestamps'] as bool? ?? false,
    darkMode: json['darkMode'] as bool? ?? true,
    autoReconnect: json['autoReconnect'] as bool? ?? false,
    reconnectDelaySec: json['reconnectDelaySec'] as int? ?? 5,
  );
}
