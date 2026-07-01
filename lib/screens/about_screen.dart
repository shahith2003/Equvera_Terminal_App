// screens/about_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/theme_state.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    return Scaffold(
      backgroundColor: ts.appBackground,
      appBar: AppBar(title: const Text('ABOUT')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: ts.appSurfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ts.appBorder),
            ),
            child: Column(children: [
              Icon(Icons.terminal, size: 56, color: ts.appPrimary),
              const SizedBox(height: 12),
              Text('EQUVERA', style: GoogleFonts.rajdhani(
                  fontSize: 32, fontWeight: FontWeight.w700,
                  color: ts.appPrimary, letterSpacing: 6)),
              Text('TERMINAL CLIENT', style: GoogleFonts.rajdhani(
                  fontSize: 14, color: ts.appLabelText, letterSpacing: 4)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: ts.appPrimaryFaint,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: ts.appBorder),
                ),
                child: Text('VERSION 1.0.0',
                    style: GoogleFonts.jetBrainsMono(
                        fontSize: 12, color: ts.appPrimary, letterSpacing: 2)),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          _card(ts, 'DESCRIPTION', ['Equvera Terminal Client is a professional industrial-grade Telnet and TCP Socket terminal for Android.']),
          const SizedBox(height: 16),
          _card(ts, 'SUPPORTED PROTOCOLS', ['• Telnet (RFC 854) — Port 23', '• TCP Socket — Custom port', '• SSH — Coming soon']),
          const SizedBox(height: 16),
          _card(ts, 'FEATURES', [
            '• Real-time terminal output', '• Touch toolbar (ESC, TAB, arrows)',
            '• Pinch-to-zoom font size', '• Long-press to copy terminal text',
            '• Command history (↑ ↓)', '• Session management',
            '• Custom theme profiles', '• Auto-reconnect', '• Export logs',
          ]),
          const SizedBox(height: 32),
          Center(child: Text('© 2024 Equvera. All rights reserved.',
              style: TextStyle(color: ts.appLabelText, fontSize: 12))),
        ],
      ),
    );
  }

  Widget _card(ThemeState ts, String title, List<String> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: ts.appPrimary, fontSize: 14,
                fontWeight: FontWeight.w700, letterSpacing: 1.5)),
            const SizedBox(height: 10),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(item, style: TextStyle(color: ts.appInputText, fontSize: 13, height: 1.5)),
            )),
          ],
        ),
      ),
    );
  }
}
