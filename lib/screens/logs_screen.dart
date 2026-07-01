// screens/logs_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../storage/local_storage.dart';
import '../services/theme_state.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});
  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  List<String> _logs = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadLogs(); }

  Future<void> _loadLogs() async {
    final logs = await LocalStorage.loadLogs();
    setState(() { _logs = logs.reversed.toList(); _loading = false; });
  }

  Future<void> _clearLogs() async {
    final ts = context.read<ThemeState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: ts.appSurfaceVariant,
        title: Text('Clear Logs', style: TextStyle(color: ts.appInputText)),
        content: Text('Delete all connection logs?', style: TextStyle(color: ts.appLabelText)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Clear', style: TextStyle(color: ts.errorText)),
          ),
        ],
      ),
    );
    if (confirmed == true) { await LocalStorage.clearLogs(); await _loadLogs(); }
  }

  Future<void> _exportLogs() async {
    if (_logs.isEmpty) return;
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/equvera_logs_${DateTime.now().millisecondsSinceEpoch}.txt');
    await file.writeAsString(_logs.join('\n'));
    await Share.shareXFiles([XFile(file.path)], text: 'Equvera Terminal Connection Logs');
  }

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    return Scaffold(
      backgroundColor: ts.appBackground,
      appBar: AppBar(
        title: const Text('CONNECTION LOGS'),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: _exportLogs),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: _clearLogs),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: ts.appPrimary))
          : _logs.isEmpty
          ? Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined, size: 48, color: ts.appBorder),
          const SizedBox(height: 12),
          Text('No logs yet', style: TextStyle(color: ts.appPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Logs are recorded when you connect', style: TextStyle(color: ts.appLabelText)),
        ],
      ))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _logs.length,
        itemBuilder: (context, i) {
          final log = _logs[i];
          final parts = log.split(' | ');
          final timestamp = parts.isNotEmpty ? parts[0] : '';
          final message = parts.length > 1 ? parts.sublist(1).join(' | ') : log;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 80,
                    child: Text(_shortTs(timestamp),
                        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: ts.appLabelText))),
                const SizedBox(width: 8),
                Expanded(child: Text(message,
                    style: GoogleFonts.jetBrainsMono(fontSize: 12, color: ts.terminalText))),
              ],
            ),
          );
        },
      ),
    );
  }

  String _shortTs(String iso) {
    try {
      final dt = DateTime.parse(iso.trim());
      return '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}:${dt.second.toString().padLeft(2,'0')}';
    } catch (_) { return iso.length > 8 ? iso.substring(0,8) : iso; }
  }
}
