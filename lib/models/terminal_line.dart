// models/terminal_line.dart
// Represents a single line in the terminal output buffer.

/// The source/type of a terminal line, used for coloring.
enum LineType {
  received,   // Data received from the server (green)
  sent,       // Command sent by the user (cyan)
  system,     // App status messages (yellow)
  error,      // Error messages (red)
}

/// A single line displayed in the terminal.
class TerminalLine {
  final String text;
  final LineType type;
  final DateTime timestamp;

  const TerminalLine({
    required this.text,
    required this.type,
    required this.timestamp,
  });

  /// Convenience constructors for each type.
  factory TerminalLine.received(String text) => TerminalLine(
    text: text,
    type: LineType.received,
    timestamp: DateTime.now(),
  );

  factory TerminalLine.sent(String text) => TerminalLine(
    text: '> $text',
    type: LineType.sent,
    timestamp: DateTime.now(),
  );

  factory TerminalLine.system(String text) => TerminalLine(
    text: '[$text]',
    type: LineType.system,
    timestamp: DateTime.now(),
  );

  factory TerminalLine.error(String text) => TerminalLine(
    text: '[ERROR] $text',
    type: LineType.error,
    timestamp: DateTime.now(),
  );
}
