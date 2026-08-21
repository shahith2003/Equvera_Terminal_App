// services/vt100_buffer.dart
// A simple VT100/ANSI screen buffer.
// Maintains a fixed grid of characters that gets updated in place
// as the server sends ANSI escape sequences — exactly like a real terminal.

class Vt100Buffer {
  final int rows;
  final int cols;

  // The screen grid — each cell is a character string
  late List<List<String>> _grid;

  // Current cursor position
  int _cursorRow = 0;
  int _cursorCol = 0;

  Vt100Buffer({this.rows = 24, this.cols = 80}) {
    _resetGrid();
  }

  void _resetGrid() {
    _grid = List.generate(rows, (_) => List.filled(cols, ' '));
  }

  /// Feed raw data from the server into the buffer.
  /// Returns true if the screen content changed.
  bool write(String data) {
    bool changed = false;
    int i = 0;

    while (i < data.length) {
      final ch = data[i];

      // ESC sequence
      if (ch == '\x1b' && i + 1 < data.length) {
        final next = data[i + 1];

        // ESC c — full reset
        if (next == 'c') {
          _resetGrid();
          _cursorRow = 0;
          _cursorCol = 0;
          changed = true;
          i += 2;
          continue;
        }

        // ESC [ — CSI sequence
        if (next == '[' && i + 2 < data.length) {
          // Read param string up to the command letter
          int j = i + 2;
          while (j < data.length &&
              (data[j].codeUnitAt(0) >= 0x30 &&
                  data[j].codeUnitAt(0) <= 0x3F)) {
            j++;
          }
          if (j >= data.length) {
            i++;
            continue;
          }

          final params = data.substring(i + 2, j);
          final cmd = data[j];
          final parts = params.isEmpty
              ? <int>[]
              : params.split(';').map((s) => int.tryParse(s) ?? 0).toList();

          int p(int idx, [int def = 1]) =>
              (idx < parts.length && parts[idx] != 0) ? parts[idx] : def;

          switch (cmd) {
            case 'H': // ESC[row;colH — move cursor
            case 'f':
              _cursorRow = (p(0, 1) - 1).clamp(0, rows - 1);
              _cursorCol = (p(1, 1) - 1).clamp(0, cols - 1);
              break;

            case 'A': // cursor up
              _cursorRow = (_cursorRow - p(0)).clamp(0, rows - 1);
              break;
            case 'B': // cursor down
              _cursorRow = (_cursorRow + p(0)).clamp(0, rows - 1);
              break;
            case 'C': // cursor right
              _cursorCol = (_cursorCol + p(0)).clamp(0, cols - 1);
              break;
            case 'D': // cursor left
              _cursorCol = (_cursorCol - p(0)).clamp(0, cols - 1);
              break;

            case 'G': // cursor to column
              _cursorCol = (p(0, 1) - 1).clamp(0, cols - 1);
              break;

            case 'd': // cursor to row
              _cursorRow = (p(0, 1) - 1).clamp(0, rows - 1);
              break;

            case 'J': // clear screen
              final mode = parts.isEmpty ? 0 : (parts[0]);
              if (mode == 2 || mode == 3) {
                // Clear entire screen
                _resetGrid();
              } else if (mode == 1) {
                // Clear from start to cursor
                for (int r = 0; r < _cursorRow; r++) {
                  _grid[r] = List.filled(cols, ' ');
                }
                for (int c = 0; c <= _cursorCol; c++) {
                  if (c < cols) _grid[_cursorRow][c] = ' ';
                }
              } else {
                // Clear from cursor to end
                for (int c = _cursorCol; c < cols; c++) {
                  _grid[_cursorRow][c] = ' ';
                }
                for (int r = _cursorRow + 1; r < rows; r++) {
                  _grid[r] = List.filled(cols, ' ');
                }
              }
              changed = true;
              break;

            case 'K': // clear line
              final mode = parts.isEmpty ? 0 : (parts[0]);
              if (mode == 2) {
                _grid[_cursorRow] = List.filled(cols, ' ');
              } else if (mode == 1) {
                for (int c = 0; c <= _cursorCol && c < cols; c++) {
                  _grid[_cursorRow][c] = ' ';
                }
              } else {
                for (int c = _cursorCol; c < cols; c++) {
                  _grid[_cursorRow][c] = ' ';
                }
              }
              changed = true;
              break;

            case 'S': // scroll up
              final n = p(0);
              for (int k = 0; k < n; k++) {
                _grid.removeAt(0);
                _grid.add(List.filled(cols, ' '));
              }
              changed = true;
              break;

            case 'T': // scroll down
              final n = p(0);
              for (int k = 0; k < n; k++) {
                _grid.removeLast();
                _grid.insert(0, List.filled(cols, ' '));
              }
              changed = true;
              break;

          // Ignore SGR (colors/bold), cursor show/hide, etc.
            case 'm':
            case 'l':
            case 'h':
            case 'r':
            case 's':
            case 'u':
            case 'n':
              break;

            default:
              break;
          }

          i = j + 1;
          continue;
        }

        // Skip other ESC sequences
        i += 2;
        continue;
      }

      // Control characters
      switch (ch) {
        case '\r':
          _cursorCol = 0;
          break;
        case '\n':
          _cursorRow++;
          if (_cursorRow >= rows) {
            // Scroll up
            _grid.removeAt(0);
            _grid.add(List.filled(cols, ' '));
            _cursorRow = rows - 1;
          }
          changed = true;
          break;
        case '\b': // backspace
          if (_cursorCol > 0) _cursorCol--;
          break;
        case '\x07': // bell — ignore
          break;
        case '\x1b': // lone ESC — ignore
          break;
        default:
        // Printable character — write to grid at cursor position
          if (ch.codeUnitAt(0) >= 32 && _cursorRow < rows && _cursorCol < cols) {
            _grid[_cursorRow][_cursorCol] = ch;
            _cursorCol++;
            if (_cursorCol >= cols) {
              _cursorCol = 0;
              _cursorRow++;
              if (_cursorRow >= rows) {
                _grid.removeAt(0);
                _grid.add(List.filled(cols, ' '));
                _cursorRow = rows - 1;
              }
            }
            changed = true;
          }
          break;
      }

      i++;
    }

    return changed;
  }

  /// Returns the screen as a list of trimmed lines for display.
  /// Empty trailing lines are excluded.
  List<String> getLines() {
    final result = <String>[];
    for (final row in _grid) {
      result.add(row.join().trimRight());
    }
    // Remove trailing blank lines
    while (result.isNotEmpty && result.last.isEmpty) {
      result.removeLast();
    }
    return result;
  }

  /// Reset the buffer completely.
  void reset() {
    _resetGrid();
    _cursorRow = 0;
    _cursorCol = 0;
  }

  int get cursorRow => _cursorRow;
  int get cursorCol => _cursorCol;
}