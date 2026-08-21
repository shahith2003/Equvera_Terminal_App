// widgets/touch_terminal.dart
// Renders terminal output as a single scrollable text buffer.
// Tap = focus only (no bytes sent to server).
// Pinch = zoom font size.
// Long press = copy all text.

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
  bool _autoScroll = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      // Pause auto-scroll if user scrolled up more than 100px from bottom
      _autoScroll = (pos.maxScrollExtent - pos.pixels) < 100;
    });
  }

  @override
  void didUpdateWidget(TouchTerminal oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Scroll to bottom when new lines arrive and user is near the bottom
    if (widget.lines.length != oldWidget.lines.length && _autoScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent,
          );
        }
      });
    }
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
    final ts = context.read<ThemeState>();

    if (widget.lines.isEmpty) {
      return _buildEmptyState(ts);
    }

    return GestureDetector(
      // Tap only gives focus — does NOT send any bytes to the server.
      // Sending cursor-move bytes on tap was causing the server to redraw
      // the screen, which duplicated the terminal content.
      onTap: () => FocusScope.of(context).unfocus(),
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
            Text(
              'TERMINAL READY',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 13, color: ts.appPrimaryFaint),
            ),
            const SizedBox(height: 4),
            Text(
              'Awaiting connection...',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 11, color: ts.appBorder),
            ),
            const SizedBox(height: 16),
            Text(
              'PINCH to zoom  •  HOLD to copy',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 10, color: ts.appLabelText),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Terminal buffer ───────────────────────────────────────────────────────────
// Renders all lines as a single Column. Flutter only lays out new children
// when they are added — existing lines are never re-rendered.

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
      case LineType.received:
        return ts.terminalText;
      case LineType.sent:
        return ts.terminalSentText;
      case LineType.system:
        return ts.terminalSystemText;
      case LineType.error:
        return ts.terminalErrorText;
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
// StatelessWidget with fixed inputs — Flutter skips re-rendering it
// unless its inputs actually change.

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