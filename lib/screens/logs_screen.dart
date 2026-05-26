// screens/logs_screen.dart
// Shows persistent connection log history with export option.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import '../storage/local_storage.dart';
import '../utils/app_theme.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  List<String> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final logs = await LocalStorage.loadLogs();
    setState(() {
      _logs = logs.reversed.toList(); // Newest first
      _loading = false;
    });
  }

  Future<void> _clearLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceVariant,
        title: const Text('Clear Logs',
            style: TextStyle(color: AppColors.inputText)),
        content: const Text('Delete all connection logs?',
            style: TextStyle(color: AppColors.labelText)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear', style: TextStyle(color: AppColors.errorText)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await LocalStorage.clearLogs();
      await _loadLogs();
    }
  }

  Future<void> _exportLogs() async {
    if (_logs.isEmpty) return;
    final content = _logs.join('\n');
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/equvera_logs_${DateTime.now().millisecondsSinceEpoch}.txt');
    await file.writeAsString(content);
    await Share.shareXFiles([XFile(file.path)],
        text: 'Equvera Terminal Connection Logs');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CONNECTION LOGS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Export Logs',
            onPressed: _exportLogs,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear Logs',
            onPressed: _clearLogs,
          ),
        ],
      ),
      body: _loading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : _logs.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.article_outlined,
                size: 48, color: AppColors.border),
            const SizedBox(height: 12),
            Text('No logs yet', style: AppTheme.headingStyle()),
            const SizedBox(height: 6),
            const Text(
              'Logs are recorded when you connect to servers',
              style: TextStyle(color: AppColors.labelText),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _logs.length,
        itemBuilder: (context, i) {
          final log = _logs[i];
          final parts = log.split(' | ');
          final timestamp = parts.isNotEmpty ? parts[0] : '';
          final message = parts.length > 1
              ? parts.sublist(1).join(' | ')
              : log;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  child: Text(
                    _shortTimestamp(timestamp),
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: AppColors.labelText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: AppColors.terminalText,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _shortTimestamp(String iso) {
    try {
      final dt = DateTime.parse(iso.trim());
      return '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}:'
          '${dt.second.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso.length > 8 ? iso.substring(0, 8) : iso;
    }
  }
}
