// widgets/touch_toolbar.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_state.dart';

typedef KeyCallback = void Function(List<int> bytes, String label);

class TouchToolbar extends StatelessWidget {
  final KeyCallback onKeyPressed;
  const TouchToolbar({super.key, required this.onKeyPressed});

  static final List<_KeyDef> _keys = [
    const _KeyDef('ESC',  [0x1B]),
    const _KeyDef('TAB',  [0x09]),
    const _KeyDef('CTRL', [0x03]),
    const _KeyDef('↑',    [0x1B, 0x5B, 0x41]),
    const _KeyDef('↓',    [0x1B, 0x5B, 0x42]),
    const _KeyDef('←',    [0x1B, 0x5B, 0x44]),
    const _KeyDef('→',    [0x1B, 0x5B, 0x43]),
    const _KeyDef('↵',    [0x0D]),
  ];

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    return Container(
      height: 44,
      color: ts.appSurface,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _keys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 4),
        itemBuilder: (context, i) {
          final key = _keys[i];
          return GestureDetector(
            onTap: () => onKeyPressed(key.bytes, key.label),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: ts.appSurfaceVariant,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ts.appBorder),
              ),
              child: Center(
                child: Text(key.label,
                    style: TextStyle(
                        color: ts.appPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            ),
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
