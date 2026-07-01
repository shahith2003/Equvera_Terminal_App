// screens/theme_manager_screen.dart
// Lists all theme profiles (built-in + custom).
// Tap to activate, Edit button to open editor, Delete for custom themes.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/theme_profile.dart';
import '../services/theme_state.dart';
import 'theme_editor_screen.dart';

class ThemeManagerScreen extends StatelessWidget {
  const ThemeManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();

    return Scaffold(
      backgroundColor: ts.appBackground,
      appBar: AppBar(
        title: const Text('THEME MANAGER'),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: ts.appPrimary),
            tooltip: 'Create new theme',
            onPressed: () => _openEditor(context, null),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionLabel(context, 'BUILT-IN THEMES'),
          ...ts.profiles
              .where((p) => p.isBuiltIn)
              .map((p) => _ThemeCard(profile: p, isActive: p.id == ts.active.id)),
          const SizedBox(height: 16),
          _sectionLabel(context, 'CUSTOM THEMES'),
          ...ts.profiles
              .where((p) => !p.isBuiltIn)
              .map((p) => _ThemeCard(profile: p, isActive: p.id == ts.active.id)),
          if (ts.profiles.where((p) => !p.isBuiltIn).isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No custom themes yet.\nTap + to create one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ts.appLabelText, fontSize: 13),
                ),
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, null),
        backgroundColor: ts.appPrimaryFaint,
        foregroundColor: ts.appPrimary,
        icon: const Icon(Icons.add),
        label: const Text('NEW THEME'),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    final ts = context.read<ThemeState>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(
        text,
        style: TextStyle(
          color: ts.appLabelText,
          fontSize: 11,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _openEditor(BuildContext context, ThemeProfile? existing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ThemeEditorScreen(existing: existing),
      ),
    );
  }
}

// ── Theme profile card ────────────────────────────────────────────────────────

class _ThemeCard extends StatelessWidget {
  final ThemeProfile profile;
  final bool isActive;

  const _ThemeCard({required this.profile, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: profile.appSurfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? profile.appPrimary : profile.appBorder,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          // ── Color swatch preview strip ──────────────────────────────────
          ClipRRect(
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(9)),
            child: SizedBox(
              height: 36,
              child: Row(
                children: [
                  _swatch(profile.appBackground),
                  _swatch(profile.appSurface),
                  _swatch(profile.appPrimary),
                  _swatch(profile.terminalBackground),
                  _swatch(profile.terminalText),
                  _swatch(profile.terminalSentText),
                  _swatch(profile.terminalSystemText),
                  _swatch(profile.terminalErrorText),
                ],
              ),
            ),
          ),
          // ── Terminal preview ────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: profile.terminalBackground,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('> connect ${profile.name.toLowerCase().replaceAll(' ', '')}',
                    style: TextStyle(
                        color: profile.terminalSentText,
                        fontSize: 11,
                        fontFamily: 'monospace')),
                Text('Connected successfully.',
                    style: TextStyle(
                        color: profile.terminalText,
                        fontSize: 11,
                        fontFamily: 'monospace')),
                Text('[System ready]',
                    style: TextStyle(
                        color: profile.terminalSystemText,
                        fontSize: 11,
                        fontFamily: 'monospace')),
              ],
            ),
          ),
          // ── Name + actions ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(
              children: [
                if (isActive)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: profile.appPrimary.withAlpha(30),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: profile.appPrimary),
                    ),
                    child: Text('ACTIVE',
                        style: TextStyle(
                            color: profile.appPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1)),
                  ),
                Expanded(
                  child: Text(
                    profile.name,
                    style: TextStyle(
                      color: ts.appInputText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (profile.isBuiltIn)
                  Icon(Icons.lock_outline,
                      size: 14, color: ts.appLabelText),
                // Edit button
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  color: ts.appLabelText,
                  tooltip: profile.isBuiltIn ? 'Duplicate & edit' : 'Edit',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ThemeEditorScreen(
                        // For built-ins, open as a copy so we never modify originals
                        existing: profile.isBuiltIn ? null : profile,
                        copyFrom: profile.isBuiltIn ? profile : null,
                      ),
                    ),
                  ),
                ),
                // Delete button — only for custom themes
                if (!profile.isBuiltIn)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    color: ts.errorText.withAlpha(180),
                    tooltip: 'Delete theme',
                    onPressed: () => _confirmDelete(context, ts),
                  ),
                // Activate button
                if (!isActive)
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, size: 22),
                    color: profile.appPrimary,
                    tooltip: 'Set active',
                    onPressed: () => ts.setActive(profile),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _swatch(Color color) =>
      Expanded(child: Container(color: color));

  Future<void> _confirmDelete(BuildContext context, ThemeState ts) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: ts.appSurfaceVariant,
        title: Text('Delete Theme',
            style: TextStyle(color: ts.appInputText)),
        content: Text('Delete "${profile.name}"?',
            style: TextStyle(color: ts.appLabelText)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete',
                style: TextStyle(color: ts.errorText)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ts.deleteProfile(profile.id);
    }
  }
}
