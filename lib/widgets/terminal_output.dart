// widgets/terminal_output.dart
// Renders the scrollable list of terminal lines with color coding.
// Supports pinch-to-zoom font size and long-press copy.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/terminal_line.dart';
import '../utils/app_theme.dart';

class TerminalOutput extends StatefulWidget {
  final List<TerminalLine> lines;
  final double fontSize;
  final bool showTimestamps;
  final bool darkMode;
  final ValueChanged<double> onFontSizeChanged;

  const TerminalOutput({
    super.key,
    required this.lines,
    required this.fontSize,
    required this.showTimestamps,
    required this.darkMode,
    required this.onFontSizeChanged,
  });

  @override
  State<TerminalOutput> createState() => _TerminalOutputState();
}

class _TerminalOutputState extends State<TerminalOutput> {
  final ScrollController _scrollController = ScrollController();
  double _baseFontSize = 13;
  double _currentFontSize = 13;

  @override
  void initState() {
    super.initState();
    _baseFontSize = widget.fontSize;
    _currentFontSize = widget.fontSize;
  }

  @override
  void didUpdateWidget(TerminalOutput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-scroll to bottom when new lines are added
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

  /// Returns the color for a terminal line type.
  Color _colorForType(LineType type) {
    switch (type) {
      case LineType.received:
        return AppColors.terminalText;
      case LineType.sent:
        return AppColors.sentText;
      case LineType.system:
        return AppColors.systemText;
      case LineType.error:
        return AppColors.errorText;
    }
  }

  /// Long-press handler: copies all terminal text to clipboard.
  void _copyTerminalText() {
    final all = widget.lines.map((l) => l.text).join('\n');
    Clipboard.setData(ClipboardData(text: all));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terminal text copied to clipboard'),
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
    final bgColor = widget.darkMode
        ? AppColors.background
        : AppColors.lightTerminalBg;

    return GestureDetector(
      // Long press → copy all text
      onLongPress: _copyTerminalText,
      // Pinch zoom → change font size
      onScaleStart: (details) {
        _baseFontSize = _currentFontSize;
      },
      onScaleUpdate: (details) {
        final newSize = (_baseFontSize * details.scale).clamp(8.0, 28.0);
        if ((newSize - _currentFontSize).abs() > 0.3) {
          setState(() => _currentFontSize = newSize);
          widget.onFontSizeChanged(newSize);
        }
      },
      child: Container(
        color: bgColor,
        child: widget.lines.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(8),
          itemCount: widget.lines.length,
          itemBuilder: (context, index) {
            final line = widget.lines[index];
            return _buildLine(line);
          },
        ),
      ),
    );
  }

  Widget _buildLine(TerminalLine line) {
    final color = _colorForType(line.type);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: RichText(
        text: TextSpan(
          children: [
            // Optional timestamp prefix
            if (widget.showTimestamps)
              TextSpan(
                text: '[${_formatTime(line.timestamp)}] ',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: _currentFontSize * 0.85,
                  color: AppColors.labelText,
                ),
              ),
            TextSpan(
              text: line.text,
              style: GoogleFonts.jetBrainsMono(
                fontSize: _currentFontSize,
                color: color,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.terminal, size: 48, color: AppColors.primaryFaint),
          const SizedBox(height: 12),
          Text(
            'TERMINAL READY',
            style: AppTheme.terminalStyle(
              color: AppColors.primaryFaint,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Awaiting connection...',
            style: AppTheme.terminalStyle(
              color: AppColors.border,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}:'
          '${dt.second.toString().padLeft(2, '0')}';
}
