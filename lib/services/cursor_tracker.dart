// services/cursor_tracker.dart
// Tracks the terminal cursor position locally.
// Updates when the user sends arrow keys or the server sends cursor data.
// Used to calculate how many arrow presses to send when user taps a position.

class CursorTracker {
  int row = 0; // current cursor row (0-based)
  int col = 0; // current cursor column (0-based)

  /// Call this every time a line is added to the terminal.
  /// Moves cursor to the start of the next line.
  void onNewLine() {
    row++;
    col = 0;
  }

  /// Call this when the user sends a command (full line).
  void onCommandSent() {
    row++;
    col = 0;
  }

  /// Call when an arrow key is sent manually.
  void onArrowKey(String direction) {
    switch (direction) {
      case 'UP':    row = (row - 1).clamp(0, 9999); break;
      case 'DOWN':  row++;                           break;
      case 'LEFT':  col = (col - 1).clamp(0, 9999); break;
      case 'RIGHT': col++;                           break;
    }
  }

  /// Given a tap position and character size, calculate target row/col
  /// and return the arrow key bytes needed to move from current to target.
  List<int> buildMoveSequence({
    required double tapX,
    required double tapY,
    required double charWidth,
    required double charHeight,
    required double scrollOffset,
    required int totalLines,
  }) {
    // Convert tap coordinates to character grid position
    final targetCol = (tapX / charWidth).floor().clamp(0, 9999);
    final targetRow = ((tapY + scrollOffset) / charHeight).floor().clamp(0, totalLines - 1);

    final bytes = <int>[];

    // Vertical movement
    final rowDiff = targetRow - row;
    if (rowDiff < 0) {
      // Move up: ESC [ A
      for (int i = 0; i < rowDiff.abs(); i++) {
        bytes.addAll([0x1B, 0x5B, 0x41]);
      }
      row = targetRow;
    } else if (rowDiff > 0) {
      // Move down: ESC [ B
      for (int i = 0; i < rowDiff; i++) {
        bytes.addAll([0x1B, 0x5B, 0x42]);
      }
      row = targetRow;
    }

    // Horizontal movement
    final colDiff = targetCol - col;
    if (colDiff < 0) {
      // Move left: ESC [ D
      for (int i = 0; i < colDiff.abs(); i++) {
        bytes.addAll([0x1B, 0x5B, 0x44]);
      }
      col = targetCol;
    } else if (colDiff > 0) {
      // Move right: ESC [ C
      for (int i = 0; i < colDiff; i++) {
        bytes.addAll([0x1B, 0x5B, 0x43]);
      }
      col = targetCol;
    }

    return bytes;
  }

  /// Reset cursor to top-left (e.g. on clear terminal).
  void reset() {
    row = 0;
    col = 0;
  }
}