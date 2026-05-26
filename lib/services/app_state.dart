// services/app_state.dart
// Central application state manager using ChangeNotifier (simple state management).
// Holds sessions list and app settings, notifies widgets on change.

import 'package:flutter/foundation.dart';
import '../models/session_model.dart';
import '../models/app_settings.dart';
import '../storage/local_storage.dart';

class AppState extends ChangeNotifier {
  List<SessionModel> _sessions = [];
  AppSettings _settings = const AppSettings();
  bool _isLoading = false;

  List<SessionModel> get sessions => List.unmodifiable(_sessions);
  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  /// Initialize - load sessions and settings from storage.
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _sessions = await LocalStorage.loadSessions();
    _settings = await LocalStorage.loadSettings();

    // Only seed demo sessions on the very first install.
    // Deleting all sessions later will NOT re-trigger this.
    final isFirstLaunch = await LocalStorage.isFirstLaunch();
    if (isFirstLaunch) {
      await _seedDemoSessions();
      await LocalStorage.markLaunched(); // Write flag — never seeds again
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── SESSIONS ────────────────────────────────────────────────────────────────

  Future<void> saveSession(SessionModel session) async {
    await LocalStorage.saveSession(session);
    _sessions = await LocalStorage.loadSessions();
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId) async {
    await LocalStorage.deleteSession(sessionId);
    _sessions.removeWhere((s) => s.id == sessionId);
    notifyListeners();
  }

  // ─── SETTINGS ────────────────────────────────────────────────────────────────

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await LocalStorage.saveSettings(updated);
    notifyListeners();
  }

  // ─── DEMO DATA ───────────────────────────────────────────────────────────────

  /// Seeds demo sessions shown on first install.
  Future<void> _seedDemoSessions() async {
    final demos = [
      SessionModel(
        id: 'demo_1',
        name: 'FICS Chess',
        host: 'freechess.org',
        port: 5000,
        protocol: 'TCP Socket',
        username: '',
        password: '',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      SessionModel(
        id: 'demo_2',
        name: 'Telehack',
        host: 'telehack.com',
        port: 23,
        protocol: 'Telnet',
        username: '',
        password: '',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      SessionModel(
        id: 'demo_3',
        name: 'ASCII Star Wars',
        host: 'towel.blinkenlights.nl',
        port: 23,
        protocol: 'Telnet',
        username: '',
        password: '',
        createdAt: DateTime.now(),
      ),
    ];

    for (final demo in demos) {
      await LocalStorage.saveSession(demo);
    }
    _sessions = await LocalStorage.loadSessions();
  }
}
