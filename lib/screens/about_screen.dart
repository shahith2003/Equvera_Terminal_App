// screens/about_screen.dart
// App info, version, and credits.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ABOUT')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // App logo / title block
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(Icons.terminal, size: 56, color: AppColors.primary),
                const SizedBox(height: 12),
                Text(
                  'EQUVERA',
                  style: GoogleFonts.rajdhani(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 6,
                  ),
                ),
                Text(
                  'TERMINAL CLIENT',
                  style: GoogleFonts.rajdhani(
                    fontSize: 14,
                    color: AppColors.labelText,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryFaint,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'VERSION 1.0.0',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: AppColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _sectionCard('DESCRIPTION', [
            'Equvera Terminal Client is a professional industrial-grade '
                'Telnet and TCP Socket terminal for Android. Built for '
                'automation engineers, network technicians, and developers '
                'who need reliable touch-friendly access to server terminals.',
          ]),
          const SizedBox(height: 16),

          _sectionCard('SUPPORTED PROTOCOLS', [
            '• Telnet (RFC 854) — Port 23',
            '• TCP Socket — Custom port',
            '• SSH — Coming in a future release',
          ]),
          const SizedBox(height: 16),

          _sectionCard('FEATURES', [
            '• Real-time terminal output',
            '• Touch toolbar (ESC, TAB, arrows, ENTER)',
            '• Pinch-to-zoom font size',
            '• Long-press to copy terminal text',
            '• Command history (↑ ↓)',
            '• Session management',
            '• Auto-reconnect',
            '• Export terminal logs',
            '• Connection log history',
            '• Dark / Light theme',
          ]),
          const SizedBox(height: 16),

          _sectionCard('TECHNOLOGY', [
            '• Flutter (Dart)',
            '• Dart TCP Sockets',
            '• SharedPreferences (local storage)',
            '• JetBrains Mono (terminal font)',
            '• Rajdhani (UI font)',
          ]),

          const SizedBox(height: 32),
          const Center(
            child: Text(
              '© 2024 Equvera. All rights reserved.',
              style: TextStyle(
                color: AppColors.labelText,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, List<String> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTheme.headingStyle()),
            const SizedBox(height: 10),
            ...items.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  item,
                  style: const TextStyle(
                    color: AppColors.inputText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
