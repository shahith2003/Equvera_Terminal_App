// widgets/session_card.dart
// A tappable card showing a saved session's details.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/session_model.dart';
import '../utils/app_theme.dart';

class SessionCard extends StatelessWidget {
  final SessionModel session;
  final VoidCallback onConnect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SessionCard({
    super.key,
    required this.session,
    required this.onConnect,
    required this.onEdit,
    required this.onDelete,
  });

  /// Icon for the protocol type.
  IconData _protocolIcon() {
    switch (session.protocol) {
      case 'SSH':
        return Icons.lock_outline;
      case 'TCP Socket':
        return Icons.cable;
      default:
        return Icons.terminal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onConnect,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Protocol icon column
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryFaint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(
                  _protocolIcon(),
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              // Session info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.name,
                      style: GoogleFonts.rajdhani(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inputText,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${session.host}:${session.port}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        color: AppColors.terminalText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      session.protocol,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.labelText,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              // Action buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: onEdit,
                    color: AppColors.labelText,
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: onDelete,
                    color: AppColors.errorText.withAlpha(180),
                    tooltip: 'Delete',
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_arrow_rounded, size: 22),
                    onPressed: onConnect,
                    color: AppColors.primary,
                    tooltip: 'Connect',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
