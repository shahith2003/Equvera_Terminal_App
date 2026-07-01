// widgets/terminal_output.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/terminal_line.dart';
import '../services/theme_state.dart';

class TerminalOutput extends StatefulWidget {
  final List<TerminalLine> lines;
  final bool showTimestamps;
  final ValueChanged<double> onFontSizeChanged;

  const TerminalOutput({
    super.key,
    required this.lines,
    required this.showTimestamps,
    required this.onFontSizeChanged,
  });

  @override
  State<TerminalOutput> createState() => _TerminalOutputState();
}

class _TerminalOutputState extends State<TerminalOutput> {
  final ScrollController _scrollController = ScrollController();
  double _baseFontSize = 13;

  @override
  void didUpdateWidget(TerminalOutput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lines.length != oldWidget.lines.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
    }
  }

  Color _colorForType(LineType type, ThemeState ts) {
    switch (type) {
      case LineType.received: return ts.terminalText;
      case LineType.sent:     return ts.terminalSentText;
      case LineType.system:   return ts.terminalSystemText;
      case LineType.error:    return ts.terminalErrorText;
    }
  }

  void _copyTerminalText(BuildContext context) {
    final all = widget.lines.map((l) => l.text).join('\n');
    Clipboard.setData(ClipboardData(text: all));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terminal text copied'), duration: Duration(seconds: 2)),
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
    final fontSize = ts.terminalFontSize;

    return GestureDetector(
      onLongPress: () => _copyTerminalText(context),
      onScaleStart: (_) => _baseFontSize = fontSize,
      onScaleUpdate: (details) {
        final newSize = (_baseFontSize * details.scale).clamp(8.0, 28.0);
        if ((newSize - fontSize).abs() > 0.3) {
          widget.onFontSizeChanged(newSize);
        }
      },
      child: Container(
        color: ts.terminalBackground,
        child: widget.lines.isEmpty
            ? _buildEmptyState(ts)
            : ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(8),
          itemCount: widget.lines.length,
          itemBuilder: (context, index) {
            final line = widget.lines[index];
            return _buildLine(line, ts, fontSize);
          },
        ),
      ),
    );
  }

  Widget _buildLine(TerminalLine line, ThemeState ts, double fontSize) {
    final color = _colorForType(line.type, ts);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: RichText(
        text: TextSpan(children: [
          if (widget.showTimestamps)
            TextSpan(
              text: '[${_fmt(line.timestamp)}] ',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: fontSize * 0.85, color: ts.appLabelText),
            ),
          TextSpan(
            text: line.text,
            style: GoogleFonts.jetBrainsMono(
                fontSize: fontSize, color: color, height: 1.4),
          ),
        ]),
      ),
    );
  }

  Widget _buildEmptyState(ThemeState ts) {
    return Center(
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
        ],
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}:'
          '${dt.second.toString().padLeft(2, '0')}';
}
