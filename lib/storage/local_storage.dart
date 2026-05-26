// storage/local_storage.dart
// Handles all persistence using SharedPreferences.
// Saves/loads sessions and app settings to device storage.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/session_model.dart';
import '../models/app_settings.dart';

class LocalStorage {
  // SharedPreferences keys
  static const String _sessionsKey = 'saved_sessions';
  static const String _settingsKey = 'app_settings';
  static const String _logsKey = 'connection_logs';

  // ─── SESSIONS ────────────────────────────────────────────────────────────────

  /// Load all saved sessions from device storage.
  static Future<List<SessionModel>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_sessionsKey) ?? [];
    return raw
        .map((s) => SessionModel.fromJsonString(s))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
  }

  /// Save a new or updated session.
  static Future<void> saveSession(SessionModel session) async {
    final prefs = await SharedPreferences.getInstance();
    final sessions = await loadSessions();

    // Replace existing session with same ID, otherwise add new
    final index = sessions.indexWhere((s) => s.id == session.id);
    if (index >= 0) {
      sessions[index] = session;
    } else {
      sessions.add(session);
    }

    await prefs.setStringList(
      _sessionsKey,
      sessions.map((s) => s.toJsonString()).toList(),
    );
  }

  /// Delete a session by its ID.
  static Future<void> deleteSession(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    final sessions = await loadSessions();
    sessions.removeWhere((s) => s.id == sessionId);
    await prefs.setStringList(
      _sessionsKey,
      sessions.map((s) => s.toJsonString()).toList(),
    );
  }

  // ─── SETTINGS ────────────────────────────────────────────────────────────────

  /// Load user settings. Returns defaults if none saved.
  static Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Persist updated app settings.
  static Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  // ─── CONNECTION LOGS ─────────────────────────────────────────────────────────

  /// Append a line to the persistent connection log.
  static Future<void> appendLog(String line) async {
    final prefs = await SharedPreferences.getInstance();
    final logs = prefs.getStringList(_logsKey) ?? [];
    logs.add('${DateTime.now().toIso8601String()} | $line');
    // Keep only last 500 log entries to avoid unbounded growth
    if (logs.length > 500) logs.removeRange(0, logs.length - 500);
    await prefs.setStringList(_logsKey, logs);
  }

  /// Load all saved connection log lines.
  static Future<List<String>> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_logsKey) ?? [];
  }

  /// Clear all connection logs.
  static Future<void> clearLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_logsKey);
  }

  static const String _launchedKey = 'has_launched_before';

  /// Returns true only on the very first app open ever.
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_launchedKey) ?? false);
  }

  /// Call after seeding so demo data is never re-seeded again.
  static Future<void> markLaunched() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_launchedKey, true);
  }

}

