// screens/theme_editor_screen.dart
// Full editor for a single theme profile.
// Shows a color picker for every property + live preview.

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/theme_profile.dart';
import '../services/theme_state.dart';

class ThemeEditorScreen extends StatefulWidget {
  /// Pass existing to edit a custom theme.
  /// Pass copyFrom to start from a copy of a built-in.
  final ThemeProfile? existing;
  final ThemeProfile? copyFrom;

  const ThemeEditorScreen({super.key, this.existing, this.copyFrom});

  @override
  State<ThemeEditorScreen> createState() => _ThemeEditorScreenState();
}

class _ThemeEditorScreenState extends State<ThemeEditorScreen> {
  late ThemeProfile _draft;
  late TextEditingController _nameCtrl;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();

    if (widget.existing != null) {
      // Edit mode
      _draft = widget.existing!;
      _nameCtrl = TextEditingController(text: _draft.name);
    } else if (widget.copyFrom != null) {
      // Duplicate mode — copy from built-in with new id
      _draft = widget.copyFrom!.copyWith(
        id: _uuid.v4(),
        name: 'Copy of ${widget.copyFrom!.name}',
        isBuiltIn: false,
      );
      _nameCtrl = TextEditingController(text: _draft.name);
    } else {
      // New theme — start from matrix green as base
      _draft = BuiltInThemes.matrixGreen.copyWith(
        id: _uuid.v4(),
        name: 'My Theme',
        isBuiltIn: false,
      );
      _nameCtrl = TextEditingController(text: _draft.name);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ── Save ──────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a theme name')),
      );
      return;
    }
    _draft = _draft.copyWith(name: _nameCtrl.text.trim());
    final ts = context.read<ThemeState>();
    await ts.saveProfile(_draft);
    // Ask if user wants to activate this theme now
    if (mounted) {
      final activate = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: ts.appSurfaceVariant,
          title: Text('Theme Saved',
              style: TextStyle(color: ts.appInputText)),
          content: Text('Apply "${_draft.name}" as the active theme?',
              style: TextStyle(color: ts.appLabelText)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Not now')),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('APPLY')),
          ],
        ),
      );
      if (activate == true) await ts.setActive(_draft);
      if (mounted) Navigator.pop(context);
    }
  }

  // ── Color picker dialog ───────────────────────────────────────────────────

  Future<void> _pickColor({
    required String label,
    required Color current,
    required ValueChanged<Color> onChanged,
  }) async {
    Color temp = current;
    final ts = context.read<ThemeState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ts.appSurfaceVariant,
        title: Text(label,
            style: TextStyle(
                color: ts.appInputText,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColorPicker(
                pickerColor: temp,
                onColorChanged: (c) => temp = c,
                enableAlpha: false,
                pickerAreaHeightPercent: 0.7,
                hexInputBar: true,
                labelTypes: const [],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              onChanged(temp);
              Navigator.pop(ctx);
            },
            child: const Text('APPLY'),
          ),
        ],
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();

    return Scaffold(
      backgroundColor: ts.appBackground,
      appBar: AppBar(
        title: Text(widget.existing != null ? 'EDIT THEME' : 'NEW THEME'),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('SAVE',
                style: TextStyle(
                    color: ts.appPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // ── Name field ──────────────────────────────────────────────────
          _buildNameField(ts),
          const SizedBox(height: 16),

          // ── Live preview ────────────────────────────────────────────────
          _buildPreview(),
          const SizedBox(height: 16),

          // ── Font size ───────────────────────────────────────────────────
          _buildFontSizeCard(ts),
          const SizedBox(height: 16),

          // ── App UI Colors ───────────────────────────────────────────────
          _sectionHeader('APP UI COLORS', ts),
          _colorRow('Background',       _draft.appBackground,     ts, (c) => setState(() => _draft = _draft.copyWith(appBackground: c))),
          _colorRow('Surface (AppBar)', _draft.appSurface,        ts, (c) => setState(() => _draft = _draft.copyWith(appSurface: c))),
          _colorRow('Card / Panel',     _draft.appSurfaceVariant, ts, (c) => setState(() => _draft = _draft.copyWith(appSurfaceVariant: c))),
          _colorRow('Border',           _draft.appBorder,         ts, (c) => setState(() => _draft = _draft.copyWith(appBorder: c))),
          _colorRow('Primary Accent',   _draft.appPrimary,        ts, (c) => setState(() => _draft = _draft.copyWith(appPrimary: c))),
          _colorRow('Primary Faint',    _draft.appPrimaryFaint,   ts, (c) => setState(() => _draft = _draft.copyWith(appPrimaryFaint: c))),
          _colorRow('Body Text',        _draft.appInputText,      ts, (c) => setState(() => _draft = _draft.copyWith(appInputText: c))),
          _colorRow('Label / Hint',     _draft.appLabelText,      ts, (c) => setState(() => _draft = _draft.copyWith(appLabelText: c))),
          _colorRow('Icons',            _draft.appIconColor,      ts, (c) => setState(() => _draft = _draft.copyWith(appIconColor: c))),
          const SizedBox(height: 16),

          // ── Terminal Colors ─────────────────────────────────────────────
          _sectionHeader('TERMINAL COLORS', ts),
          _colorRow('Terminal Background', _draft.terminalBackground, ts, (c) => setState(() => _draft = _draft.copyWith(terminalBackground: c))),
          _colorRow('Received Text',       _draft.terminalText,       ts, (c) => setState(() => _draft = _draft.copyWith(terminalText: c))),
          _colorRow('Sent Commands',       _draft.terminalSentText,   ts, (c) => setState(() => _draft = _draft.copyWith(terminalSentText: c))),
          _colorRow('System Messages',     _draft.terminalSystemText, ts, (c) => setState(() => _draft = _draft.copyWith(terminalSystemText: c))),
          _colorRow('Error Messages',      _draft.terminalErrorText,  ts, (c) => setState(() => _draft = _draft.copyWith(terminalErrorText: c))),

          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _save,
        backgroundColor: _draft.appPrimaryFaint,
        foregroundColor: _draft.appPrimary,
        icon: const Icon(Icons.save_outlined),
        label: const Text('SAVE THEME'),
      ),
    );
  }

  Widget _buildNameField(ThemeState ts) {
    return TextField(
      controller: _nameCtrl,
      style: TextStyle(color: ts.appInputText, fontSize: 16),
      decoration: InputDecoration(
        labelText: 'Theme Name',
        prefixIcon: Icon(Icons.palette_outlined, color: ts.appIconColor),
      ),
    );
  }

  /// Live mini-preview using the current draft colors.
  Widget _buildPreview() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _draft.appBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AppBar preview
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _draft.appSurface,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Row(
              children: [
                Icon(Icons.terminal, color: _draft.appPrimary, size: 18),
                const SizedBox(width: 8),
                Text('EQUVERA TERMINAL',
                    style: TextStyle(
                        color: _draft.appPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2)),
              ],
            ),
          ),
          // Terminal area preview
          Container(
            width: double.infinity,
            color: _draft.terminalBackground,
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('> connect 192.168.1.1',
                    style: TextStyle(
                        color: _draft.terminalSentText,
                        fontSize: _draft.terminalFontSize,
                        fontFamily: 'monospace')),
                Text('Welcome to Equvera Terminal',
                    style: TextStyle(
                        color: _draft.terminalText,
                        fontSize: _draft.terminalFontSize,
                        fontFamily: 'monospace')),
                Text('[Connected to 192.168.1.1:23]',
                    style: TextStyle(
                        color: _draft.terminalSystemText,
                        fontSize: _draft.terminalFontSize,
                        fontFamily: 'monospace')),
                Text('[ERROR] Connection timeout',
                    style: TextStyle(
                        color: _draft.terminalErrorText,
                        fontSize: _draft.terminalFontSize,
                        fontFamily: 'monospace')),
              ],
            ),
          ),
          // Bottom bar preview
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _draft.appSurface,
              borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(8)),
            ),
            child: Row(
              children: [
                Text('\$ ',
                    style: TextStyle(
                        color: _draft.appPrimary,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace')),
                Expanded(
                  child: Text('Type a command...',
                      style: TextStyle(
                          color: _draft.appLabelText,
                          fontSize: 12,
                          fontFamily: 'monospace')),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _draft.appPrimaryFaint,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _draft.appBorder),
                  ),
                  child: Text('SEND',
                      style: TextStyle(
                          color: _draft.appPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontSizeCard(ThemeState ts) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ts.appSurfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ts.appBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Terminal Font Size',
                  style: TextStyle(
                      color: ts.appLabelText,
                      fontSize: 13,
                      letterSpacing: 1)),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _draft.appPrimaryFaint,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: _draft.appBorder),
                ),
                child: Text(
                  _draft.terminalFontSize.toStringAsFixed(1),
                  style: TextStyle(
                      color: _draft.appPrimary,
                      fontSize: 13,
                      fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
          Slider(
            value: _draft.terminalFontSize,
            min: 8,
            max: 24,
            divisions: 16,
            activeColor: _draft.appPrimary,
            inactiveColor: _draft.appBorder,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(terminalFontSize: v)),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text, ThemeState ts) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: ts.appPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _colorRow(
      String label,
      Color color,
      ThemeState ts,
      ValueChanged<Color> onChanged,
      ) {
    return GestureDetector(
      onTap: () => _pickColor(
        label: label,
        current: color,
        onChanged: onChanged,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: ts.appSurfaceVariant,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: ts.appBorder),
        ),
        child: Row(
          children: [
            // Color preview circle
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: ts.appBorder, width: 2),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: ts.appInputText, fontSize: 13),
              ),
            ),
            // Hex value
            Text(
              '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
              style: TextStyle(
                color: ts.appLabelText,
                fontSize: 11,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: ts.appIconColor, size: 18),
          ],
        ),
      ),
    );
  }
}
