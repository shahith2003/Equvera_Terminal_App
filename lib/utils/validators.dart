// utils/validators.dart
// Input validation helpers for the connection form.

import 'package:intl/intl.dart';

class Validators {
  /// Validates an IP address or hostname.
  /// Accepts IPv4, IPv6, and hostnames like "server.local"
  static String? validateHost(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Host/IP address is required';
    }
    final v = value.trim();
    // Very basic hostname/IP check - allow letters, digits, dots, colons, hyphens
    final validPattern = RegExp(r'^[a-zA-Z0-9.\-:]+$');
    if (!validPattern.hasMatch(v)) {
      return 'Invalid host format';
    }
    return null;
  }

  /// Validates a TCP port number (1–65535).
  static String? validatePort(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Port number is required';
    }
    final port = int.tryParse(value.trim());
    if (port == null) return 'Port must be a number';
    if (port < 1 || port > 65535) return 'Port must be between 1 and 65535';
    return null;
  }

  /// Validates a session name.
  static String? validateSessionName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Session name is required';
    }
    if (value.trim().length > 50) {
      return 'Name too long (max 50 chars)';
    }
    return null;
  }
}

/// Utility functions used across the app.
class AppUtils {
  /// Format a DateTime as a terminal-style timestamp.
  static String formatTimestamp(DateTime dt) {
    return DateFormat('HH:mm:ss').format(dt);
  }

  /// Format a DateTime for the log screen.
  static String formatLogTimestamp(String isoString) {
    try {
      final dt = DateTime.parse(isoString.split('|').first.trim());
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(dt);
    } catch (_) {
      return isoString;
    }
  }

  /// Get a color for a connection state status indicator.
  static String connectionStateLabel(dynamic state) {
    switch (state.toString()) {
      case 'ConnectionState.connected':
        return 'CONNECTED';
      case 'ConnectionState.connecting':
        return 'CONNECTING';
      case 'ConnectionState.reconnecting':
        return 'RECONNECTING';
      case 'ConnectionState.error':
        return 'ERROR';
      default:
        return 'OFFLINE';
    }
  }

  /// Default port number for a given protocol.
  static int defaultPort(String protocol) {
    switch (protocol) {
      case 'Telnet':
        return 23;
      case 'SSH':
        return 22;
      case 'TCP Socket':
        return 1234;
      default:
        return 23;
    }
  }
}
