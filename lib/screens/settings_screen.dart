// screens/settings_screen.dart
// Lets users adjust font size, timestamps, theme, and reconnect settings.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../models/app_settings.dart';
import '../utils/app_theme.dart';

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
        const SnackBar(content: Text('Settings saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader('TERMINAL'),
          _buildFontSizeSlider(),
          _buildSwitchTile(
            label: 'Show Timestamps',
            subtitle: 'Display time prefix on each line',
            value: _settings.showTimestamps,
            onChanged: (v) =>
                setState(() => _settings = _settings.copyWith(showTimestamps: v)),
          ),
          const Divider(height: 32),
          _sectionHeader('APPEARANCE'),
          _buildSwitchTile(
            label: 'Dark Mode',
            subtitle: 'Industrial dark terminal theme',
            value: _settings.darkMode,
            onChanged: (v) =>
                setState(() => _settings = _settings.copyWith(darkMode: v)),
          ),
          const Divider(height: 32),
          _sectionHeader('CONNECTION'),
          _buildSwitchTile(
            label: 'Auto Reconnect',
            subtitle: 'Reconnect automatically on disconnect',
            value: _settings.autoReconnect,
            onChanged: (v) =>
                setState(() => _settings = _settings.copyWith(autoReconnect: v)),
          ),
          if (_settings.autoReconnect) _buildReconnectDelay(),
          const SizedBox(height: 32),
          // Save button
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('SAVE SETTINGS'),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: AppTheme.headingStyle()),
    );
  }

  Widget _buildFontSizeSlider() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Terminal Font Size', style: AppTheme.labelStyle()),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryFaint,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    _settings.fontSize.toStringAsFixed(1),
                    style: GoogleFonts.jetBrainsMono(
                        color: AppColors.primary, fontSize: 13),
                  ),
                ),
              ],
            ),
            Slider(
              value: _settings.fontSize,
              min: 8,
              max: 24,
              divisions: 16,
              activeColor: AppColors.primary,
              inactiveColor: AppColors.border,
              onChanged: (v) =>
                  setState(() => _settings = _settings.copyWith(fontSize: v)),
            ),
            // Preview of font size
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'root@equvera:~\$ ping 192.168.1.1',
                style: GoogleFonts.jetBrainsMono(
                  color: AppColors.terminalText,
                  fontSize: _settings.fontSize,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      child: SwitchListTile(
        title: Text(label,
            style: const TextStyle(color: AppColors.inputText, fontSize: 14)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: AppColors.labelText, fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      ),
    );
  }

  Widget _buildReconnectDelay() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reconnect Delay (seconds)', style: AppTheme.labelStyle()),
                Text(
                  '${_settings.reconnectDelaySec}s',
                  style: GoogleFonts.jetBrainsMono(
                      color: AppColors.primary, fontSize: 13),
                ),
              ],
            ),
            Slider(
              value: _settings.reconnectDelaySec.toDouble(),
              min: 2,
              max: 30,
              divisions: 14,
              activeColor: AppColors.primary,
              inactiveColor: AppColors.border,
              onChanged: (v) => setState(() =>
              _settings = _settings.copyWith(reconnectDelaySec: v.toInt())),
            ),
          ],
        ),
      ),
    );
  }
}
