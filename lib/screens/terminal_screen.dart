// screens/terminal_screen.dart
// Full-screen terminal after connecting to a server.
// Shows live output, accepts user input, and provides touch toolbar.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

import '../models/session_model.dart';
import '../models/terminal_line.dart';
import '../services/telnet_service.dart' as svc;
import '../services/app_state.dart';
import '../storage/local_storage.dart';
import '../utils/app_theme.dart';
import '../widgets/terminal_output.dart';
import '../widgets/touch_toolbar.dart';
import '../widgets/status_indicator.dart';

class TerminalScreen extends StatefulWidget {
  final SessionModel session;

  const TerminalScreen({super.key, required this.session});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final svc.TelnetService _telnet = svc.TelnetService();
  final TextEditingController _inputCtrl = TextEditingController();
  final FocusNode _inputFocus = FocusNode();

  svc.ConnectionState _connState = svc.ConnectionState.disconnected;
  String _statusMessage = '';
  List<TerminalLine> _lines = [];
  List<String> _commandHistory = [];    // Up/down to recall previous commands
  int _historyIndex = -1;
  double _fontSize = 13;
  bool _showTimestamps = false;
  bool _darkMode = true;
  bool _showInput = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _setupTelnet();
    // Auto-connect when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) => _connect());
  }

  void _loadSettings() {
    final settings = context.read<AppState>().settings;
    _fontSize = settings.fontSize;
    _showTimestamps = settings.showTimestamps;
    _darkMode = settings.darkMode;
  }

  void _setupTelnet() {
    _telnet.onDataReceived = (data) {
      // Split on newlines and add each as a terminal line
      final lines = data.split(RegExp(r'\r?\n'));
      setState(() {
        for (final line in lines) {
          if (line.isNotEmpty) {
            _lines.add(TerminalLine.received(line));
          }
        }
      });
    };

    _telnet.onStateChanged = (state, message) {
      setState(() {
        _connState = state;
        _statusMessage = message;
      });
      // Log state changes to persistent logs
      LocalStorage.appendLog('${widget.session.name} - $message');

      // Add system message to terminal
      _addSystemLine(message);

      // If connected and username is set, send it
      if (state == svc.ConnectionState.connected &&
          widget.session.username.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _telnet.sendCommand(widget.session.username);
        });
      }
    };
  }

  Future<void> _connect() async {
    final settings = context.read<AppState>().settings;
    _addSystemLine(
        'Connecting to ${widget.session.host}:${widget.session.port}...');

    await _telnet.connect(
      host: widget.session.host,
      port: widget.session.port,
      timeoutSec: 10,
      autoReconnect: settings.autoReconnect,
      reconnectDelaySec: settings.reconnectDelaySec,
    );
  }

  void _addSystemLine(String text) {
    setState(() => _lines.add(TerminalLine.system(text)));
  }

  void _sendCommand() {
    final cmd = _inputCtrl.text;
    if (cmd.isEmpty) return;

    // Add to history
    _commandHistory.insert(0, cmd);
    _historyIndex = -1;
    if (_commandHistory.length > 50) _commandHistory.removeLast();

    // Show in terminal as sent
    setState(() => _lines.add(TerminalLine.sent(cmd)));

    // Send to server
    _telnet.sendCommand(cmd);
    _inputCtrl.clear();
    _inputFocus.requestFocus();
  }

  /// Navigate command history with up/down arrow direction.
  void _navigateHistory(bool goUp) {
    if (_commandHistory.isEmpty) return;
    setState(() {
      if (goUp) {
        _historyIndex = (_historyIndex + 1).clamp(0, _commandHistory.length - 1);
      } else {
        _historyIndex = (_historyIndex - 1).clamp(-1, _commandHistory.length - 1);
      }
      if (_historyIndex < 0) {
        _inputCtrl.clear();
      } else {
        _inputCtrl.text = _commandHistory[_historyIndex];
        _inputCtrl.selection = TextSelection.fromPosition(
            TextPosition(offset: _inputCtrl.text.length));
      }
    });
  }

  void _clearTerminal() {
    setState(() => _lines.clear());
    _addSystemLine('Terminal cleared');
  }

  Future<void> _exportLogs() async {
    try {
      final content = _lines
          .map((l) => '[${_formatTime(l.timestamp)}] ${l.text}')
          .join('\n');
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/equvera_terminal_${DateTime.now().millisecondsSinceEpoch}.txt');
      await file.writeAsString(content);
      await Share.shareXFiles([XFile(file.path)],
          text: 'Equvera Terminal Log - ${widget.session.name}');
    } catch (e) {
      _addSystemLine('Export failed: $e');
    }
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}:'
          '${dt.second.toString().padLeft(2, '0')}';

  Future<void> _disconnect() async {
    await _telnet.disconnect();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _telnet.dispose();
    _inputCtrl.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Terminal output area ───────────────────────────────────────────
          Expanded(
            child: TerminalOutput(
              lines: _lines,
              fontSize: _fontSize,
              showTimestamps: _showTimestamps,
              darkMode: _darkMode,
              onFontSizeChanged: (size) => setState(() => _fontSize = size),
            ),
          ),
          // ── Special-key touch toolbar ──────────────────────────────────────
          TouchToolbar(
            onKeyPressed: (bytes, label) {
              if (bytes.length == 1 && bytes[0] == 0x0D) {
                // Enter key
                _sendCommand();
              } else {
                _telnet.sendRaw(bytes);
                _addSystemLine('Sent: $label');
              }
            },
          ),
          // ── Command input row ──────────────────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _showInput ? _buildInputRow() : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: _disconnect,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.session.name.toUpperCase(),
            style: GoogleFonts.rajdhani(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: AppColors.primary,
            ),
          ),
          StatusIndicator(state: _connState, label: _statusLabel()),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.access_time, size: 20),
          tooltip: 'Toggle Timestamps',
          onPressed: () =>
              setState(() => _showTimestamps = !_showTimestamps),
          color: _showTimestamps ? AppColors.primary : AppColors.iconColor,
        ),
        IconButton(
          icon: const Icon(Icons.cleaning_services_outlined, size: 20),
          tooltip: 'Clear Terminal',
          onPressed: _clearTerminal,
        ),
        IconButton(
          icon: const Icon(Icons.share_outlined, size: 20),
          tooltip: 'Export Logs',
          onPressed: _exportLogs,
        ),
        PopupMenuButton<String>(
          color: AppColors.surfaceVariant,
          onSelected: (val) {
            if (val == 'disconnect') _disconnect();
            if (val == 'toggleInput') {
              setState(() => _showInput = !_showInput);
            }
            if (val == 'reconnect') _connect();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'toggleInput',
              child: Text('Toggle Input Bar'),
            ),
            const PopupMenuItem(
              value: 'reconnect',
              child: Text('Reconnect'),
            ),
            PopupMenuItem(
              value: 'disconnect',
              child: Text('Disconnect',
                  style: TextStyle(color: AppColors.errorText)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputRow() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          // Prompt symbol
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              '\$',
              style: GoogleFonts.jetBrainsMono(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Input field
          Expanded(
            child: TextField(
              controller: _inputCtrl,
              focusNode: _inputFocus,
              style: GoogleFonts.jetBrainsMono(
                color: AppColors.inputText,
                fontSize: _fontSize,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
                hintText: 'Type command...',
                hintStyle: TextStyle(color: AppColors.border),
              ),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendCommand(),
              // Handle up/down arrows for history (only works with hardware keyboard)
              onChanged: (_) => setState(() => _historyIndex = -1),
            ),
          ),
          // History up
          GestureDetector(
            onTap: () => _navigateHistory(true),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.arrow_upward, size: 18,
                  color: AppColors.iconColor),
            ),
          ),
          // History down
          GestureDetector(
            onTap: () => _navigateHistory(false),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.arrow_downward, size: 18,
                  color: AppColors.iconColor),
            ),
          ),
          // Send button
          GestureDetector(
            onTap: _sendCommand,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _connState == svc.ConnectionState.connected
                    ? AppColors.primaryFaint
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'SEND',
                style: GoogleFonts.rajdhani(
                  color: _connState == svc.ConnectionState.connected
                      ? AppColors.primary
                      : AppColors.labelText,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel() {
    switch (_connState) {
      case svc.ConnectionState.connected:
        return 'CONNECTED';
      case svc.ConnectionState.connecting:
        return 'CONNECTING';
      case svc.ConnectionState.reconnecting:
        return 'RECONNECTING';
      case svc.ConnectionState.error:
        return 'ERROR';
      case svc.ConnectionState.disconnected:
        return 'OFFLINE';
    }
  }
}
