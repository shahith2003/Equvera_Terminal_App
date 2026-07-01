// screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/theme_state.dart';
import '../models/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _settings = context.read<AppState>().settings;
      _loaded = true;
    }
  }

  Future<void> _save() async {
    await context.read<AppState>().updateSettings(_settings);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    return Scaffold(
      backgroundColor: ts.appBackground,
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header('TERMINAL', ts),
          _buildSwitchTile(ts, label: 'Show Timestamps',
              subtitle: 'Display time prefix on each line',
              value: _settings.showTimestamps,
              onChanged: (v) => setState(() => _settings = _settings.copyWith(showTimestamps: v))),
          Divider(height: 32, color: ts.appBorder),
          _header('CONNECTION', ts),
          _buildSwitchTile(ts, label: 'Auto Reconnect',
              subtitle: 'Reconnect automatically on disconnect',
              value: _settings.autoReconnect,
              onChanged: (v) => setState(() => _settings = _settings.copyWith(autoReconnect: v))),
          if (_settings.autoReconnect) _buildReconnectDelay(ts),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('SAVE SETTINGS'),
          ),
        ],
      ),
    );
  }

  Widget _header(String text, ThemeState ts) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: TextStyle(
        color: ts.appPrimary, fontSize: 16,
        fontWeight: FontWeight.w700, letterSpacing: 1.5)),
  );

  Widget _buildSwitchTile(ThemeState ts, {
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      child: SwitchListTile(
        title: Text(label, style: TextStyle(color: ts.appInputText, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(color: ts.appLabelText, fontSize: 12)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildReconnectDelay(ThemeState ts) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reconnect Delay (seconds)',
                    style: TextStyle(color: ts.appLabelText, fontSize: 13)),
                Text('${_settings.reconnectDelaySec}s',
                    style: GoogleFonts.jetBrainsMono(
                        color: ts.appPrimary, fontSize: 13)),
              ],
            ),
            Slider(
              value: _settings.reconnectDelaySec.toDouble(),
              min: 2, max: 30, divisions: 14,
              onChanged: (v) => setState(() =>
              _settings = _settings.copyWith(reconnectDelaySec: v.toInt())),
            ),
          ],
        ),
      ),
    );
  }
}
