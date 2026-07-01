// widgets/touch_terminal.dart
// Renders terminal output as a single scrollable text buffer.
// Never rebuilds existing lines — only appends new ones.
// Single tap = move cursor, pinch = zoom, long press = copy.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/terminal_line.dart';
import '../services/cursor_tracker.dart';
import '../services/theme_state.dart';

typedef BytesCallback = void Function(List<int> bytes);

class TouchTerminal extends StatefulWidget {
  final List<TerminalLine> lines;
  final bool showTimestamps;
  final CursorTracker cursorTracker;
  final BytesCallback onTapMove;
  final ValueChanged<double> onFontSizeChanged;

  const TouchTerminal({
    super.key,
    required this.lines,
    required this.showTimestamps,
    required this.cursorTracker,
    required this.onTapMove,
    required this.onFontSizeChanged,
  });

  @override
  State<TouchTerminal> createState() => _TouchTerminalState();
}

class _TouchTerminalState extends State<TouchTerminal> {
  final ScrollController _scrollController = ScrollController();
  double _baseFontSize = 13;

  // Only scroll to bottom when user is already near the bottom
  bool _autoScroll = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      // If user scrolled up more than 100px from bottom, pause auto-scroll
      _autoScroll = (pos.maxScrollExtent - pos.pixels) < 100;
    });
  }

  @override
  void didUpdateWidget(TouchTerminal oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only scroll if new lines were added AND user is near bottom
    if (widget.lines.length > oldWidget.lines.length && _autoScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent,
          );
        }
      });
    }
  }

  double get _charWidth => (context.read<ThemeState>().terminalFontSize) * 0.601;
  double get _charHeight => (context.read<ThemeState>().terminalFontSize) * 1.4;

  void _onTapDown(TapDownDetails details, ThemeState ts) {
    if (widget.lines.isEmpty) return;

    final scrollOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    final tapX = (details.localPosition.dx - 8).clamp(0.0, double.infinity);
    final tapY = details.localPosition.dy;

    final bytes = widget.cursorTracker.buildMoveSequence(
      tapX: tapX,
      tapY: tapY,
      charWidth: _charWidth,
      charHeight: _charHeight,
      scrollOffset: scrollOffset,
      totalLines: widget.lines.length,
    );

    if (bytes.isNotEmpty) widget.onTapMove(bytes);
  }

  void _onLongPress() {
    final all = widget.lines.map((l) => l.text).join('\n');
    Clipboard.setData(ClipboardData(text: all));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terminal text copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();

    if (widget.lines.isEmpty) {
      return _buildEmptyState(ts);
    }

    return GestureDetector(
      onTapDown: (d) => _onTapDown(d, ts),
      onLongPress: _onLongPress,
      onScaleStart: (_) => _baseFontSize = ts.terminalFontSize,
      onScaleUpdate: (details) {
        if (details.pointerCount < 2) return;
        final newSize =
        (_baseFontSize * details.scale).clamp(8.0, 28.0);
        if ((newSize - ts.terminalFontSize).abs() > 0.3) {
          widget.onFontSizeChanged(newSize);
        }
      },
      child: Container(
        color: ts.terminalBackground,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(8),
          // RepaintBoundary = the scroll area repaints independently
          // from the rest of the screen
          child: RepaintBoundary(
            child: _TerminalBuffer(
              lines: widget.lines,
              showTimestamps: widget.showTimestamps,
              ts: ts,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeState ts) {
    return Container(
      color: ts.terminalBackground,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.terminal, size: 48, color: ts.appPrimaryFaint),
            const SizedBox(height: 12),
            Text('TERMINAL READY',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 13, color: ts.appPrimaryFaint)),
            const SizedBox(height: 4),
            Text('Awaiting connection...',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 11, color: ts.appBorder)),
            const SizedBox(height: 16),
            Text('TAP to move cursor  •  PINCH to zoom  •  HOLD to copy',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10, color: ts.appLabelText)),
          ],
        ),
      ),
    );
  }
}

// ── Terminal buffer widget ────────────────────────────────────────────────────
// This widget renders ALL lines as a single Column.
// Flutter's Column never re-renders existing children when new ones are added
// at the bottom — only the new child is laid out and painted.

class _TerminalBuffer extends StatelessWidget {
  final List<TerminalLine> lines;
  final bool showTimestamps;
  final ThemeState ts;

  const _TerminalBuffer({
    required this.lines,
    required this.showTimestamps,
    required this.ts,
  });

  Color _colorForType(LineType type) {
    switch (type) {
      case LineType.received: return ts.terminalText;
      case LineType.sent:     return ts.terminalSentText;
      case LineType.system:   return ts.terminalSystemText;
      case LineType.error:    return ts.terminalErrorText;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          _TerminalLine(
            line: line,
            color: _colorForType(line.type),
            fontSize: ts.terminalFontSize,
            labelColor: ts.appLabelText,
            showTimestamp: showTimestamps,
          ),
      ],
    );
  }
}

// ── Single terminal line ──────────────────────────────────────────────────────
// Each line is its own widget with a const-friendly structure.
// Because it has no state and its inputs don't change after creation,
// Flutter skips re-rendering it when the parent rebuilds.

class _TerminalLine extends StatelessWidget {
  final TerminalLine line;
  final Color color;
  final double fontSize;
  final Color labelColor;
  final bool showTimestamp;

  const _TerminalLine({
    required this.line,
    required this.color,
    required this.fontSize,
    required this.labelColor,
    required this.showTimestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: RichText(
        text: TextSpan(
          children: [
            if (showTimestamp)
              TextSpan(
                text: '[${_fmt(line.timestamp)}] ',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: fontSize * 0.85,
                  color: labelColor,
                ),
              ),
            TextSpan(
              text: line.text,
              style: GoogleFonts.jetBrainsMono(
                fontSize: fontSize,
                color: color,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}:'
          '${dt.second.toString().padLeft(2, '0')}';
}