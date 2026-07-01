// widgets/session_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/session_model.dart';
import '../services/theme_state.dart';

class SessionCard extends StatelessWidget {
  final SessionModel session;
  final VoidCallback onConnect;
  final VoidCallback onEdit;

  const SessionCard({
    super.key,
    required this.session,
    required this.onConnect,
    required this.onEdit,
  });

  IconData _protocolIcon() {
    switch (session.protocol) {
      case 'SSH': return Icons.lock_outline;
      case 'TCP Socket': return Icons.cable;
      default: return Icons.terminal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onConnect,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: ts.appPrimaryFaint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: ts.appBorder),
                ),
                child: Icon(_protocolIcon(), color: ts.appPrimary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(session.name,
                        style: GoogleFonts.rajdhani(
                          fontSize: 15, fontWeight: FontWeight.w600,
                          color: ts.appInputText, letterSpacing: 0.5,
                        )),
                    const SizedBox(height: 3),
                    Text('${session.host}:${session.port}',
                        style: GoogleFonts.jetBrainsMono(
                            fontSize: 11, color: ts.terminalText)),
                    const SizedBox(height: 2),
                    Text(session.protocol,
                        style: TextStyle(fontSize: 11, color: ts.appLabelText, letterSpacing: 0.8)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: onEdit, color: ts.appLabelText, tooltip: 'Edit',
              ),
              IconButton(
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                onPressed: onConnect, color: ts.appPrimary, tooltip: 'Connect',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
