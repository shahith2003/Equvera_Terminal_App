// models/session_model.dart
// Defines the data structure for a saved server session.

import 'dart:convert';

/// Represents a saved Telnet/TCP server session profile.
class SessionModel {
  final String id;         // Unique identifier
  final String name;       // User-defined session name
  final String host;       // IP address or hostname
  final int port;          // Port number (e.g., 23 for Telnet)
  final String protocol;   // 'Telnet', 'TCP Socket', or 'SSH'
  final String username;   // Optional login username
  final String password;   // Optional login password
  final DateTime createdAt;

  const SessionModel({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.protocol,
    this.username = '',
    this.password = '',
    required this.createdAt,
  });

  /// Create a copy with updated fields.
  SessionModel copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? protocol,
    String? username,
    String? password,
    DateTime? createdAt,
  }) {
    return SessionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      username: username ?? this.username,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to JSON map for local storage.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'host': host,
    'port': port,
    'protocol': protocol,
    'username': username,
    'password': password,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Create from JSON map (loaded from storage).
  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
    id: json['id'] as String,
    name: json['name'] as String,
    host: json['host'] as String,
    port: json['port'] as int,
    protocol: json['protocol'] as String,
    username: json['username'] as String? ?? '',
    password: json['password'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  /// Serialize to JSON string.
  String toJsonString() => jsonEncode(toJson());

  /// Deserialize from JSON string.
  factory SessionModel.fromJsonString(String jsonStr) =>
      SessionModel.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
}
