// widgets/touch_toolbar.dart
// A floating strip of special-key buttons for touch terminals.
// Provides ESC, TAB, CTRL, arrow keys, and ENTER.

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Callback type: called with the raw bytes to send.
typedef KeyCallback = void Function(List<int> bytes, String label);

class TouchToolbar extends StatelessWidget {
  final KeyCallback onKeyPressed;

  const TouchToolbar({super.key, required this.onKeyPressed});

  // ─── Key Definitions ─────────────────────────────────────────────────────────
  // Each entry: label to show, bytes to send.
  // VT100/ANSI escape sequences are used for arrow keys.

  static final List<_KeyDef> _keys = [
    const _KeyDef('ESC', [0x1B]),              // Escape
    const _KeyDef('TAB', [0x09]),              // Tab
    const _KeyDef('CTRL', [0x03]),             // Ctrl-C (interrupt)
    const _KeyDef('↑', [0x1B, 0x5B, 0x41]),   // Arrow Up (ESC [ A)
    const _KeyDef('↓', [0x1B, 0x5B, 0x42]),   // Arrow Down (ESC [ B)
    const _KeyDef('←', [0x1B, 0x5B, 0x44]),   // Arrow Left (ESC [ D)
    const _KeyDef('→', [0x1B, 0x5B, 0x43]),   // Arrow Right (ESC [ C)
    const _KeyDef('↵', [0x0D]),               // Enter (carriage return)
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      color: AppColors.surface,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _keys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 4),
        itemBuilder: (context, i) {
          final key = _keys[i];
          return _KeyButton(
            label: key.label,
            onTap: () => onKeyPressed(key.bytes, key.label),
          );
        },
      ),
    );
  }
}

class _KeyDef {
  final String label;
  final List<int> bytes;
  const _KeyDef(this.label, this.bytes);
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
