// screens/terminal_screen.dart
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
import '../services/theme_state.dart';
import '../storage/local_storage.dart';
import '../widgets/touch_toolbar.dart';
import '../widgets/status_indicator.dart';
import '../services/cursor_tracker.dart';
import '../widgets/touch_terminal.dart';

class TerminalScreen extends StatefulWidget {
  final SessionModel session;
  const TerminalScreen({super.key, required this.session});
  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final svc.TelnetService _telnet = svc.TelnetService();
  final TextEditingController _inputCtrl = TextEditingController();
  final CursorTracker _cursorTracker = CursorTracker();
  final FocusNode _inputFocus = FocusNode();

  svc.ConnectionState _connState = svc.ConnectionState.disconnected;
  final List<TerminalLine> _lines = [];
  final List<String> _commandHistory = [];
  int _historyIndex = -1;
  bool _showTimestamps = false;
  bool _showInput = true;

  @override
  void initState() {
    super.initState();
    _showTimestamps = context.read<AppState>().settings.showTimestamps;
    _setupTelnet();
    WidgetsBinding.instance.addPostFrameCallback((_) => _connect());
  }

  void _setupTelnet() {
    _telnet.onDataReceived = (data) {
      // Strip ANSI escape sequences before splitting into lines,
      // but first check if this chunk is a full screen redraw.
      final isRedraw = svc.TelnetService.containsClearScreen(data);

      // Remove all ANSI escape codes (colors, cursor moves, clear screen)
      // so they don't show up as garbled text.
      final cleanedText = data.replaceAll(RegExp(r'\x1b\[[0-9;]*[a-zA-Z]'), '')
          .replaceAll('\x1bc', '');

      final lines = cleanedText.split(RegExp(r'\r?\n'));
      final newLines = <TerminalLine>[];
      for (final line in lines) {
        if (line.isNotEmpty) {
          newLines.add(TerminalLine.received(line));
        }
      }

      if (newLines.isNotEmpty) {
        setState(() {
          if (isRedraw) {
            // Full screen redraw: replace the menu instead of appending below it
            _lines
              ..clear()
              ..addAll(newLines);
            _cursorTracker.reset();
          } else {
            _lines.addAll(newLines);
            for (final _ in newLines) {
              _cursorTracker.onNewLine();
            }
          }
        });
      }
    };
    _telnet.onStateChanged = (state, message) {
      setState(() => _connState = state);
      LocalStorage.appendLog('${widget.session.name} - $message');
      _addSystemLine(message);
      if (state == svc.ConnectionState.connected &&
          widget.session.username.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 500),
                () => _telnet.sendCommand(widget.session.username));
      }
    };
  }

  Future<void> _connect() async {
    final settings = context.read<AppState>().settings;
    _addSystemLine('Connecting to ${widget.session.host}:${widget.session.port}...');
    await _telnet.connect(
      host: widget.session.host,
      port: widget.session.port,
      timeoutSec: 10,
      autoReconnect: settings.autoReconnect,
      reconnectDelaySec: settings.reconnectDelaySec,
    );
  }

  void _addSystemLine(String text) =>
      setState(() => _lines.add(TerminalLine.system(text)));

  void _sendCommand() {
    final cmd = _inputCtrl.text;
    if (cmd.isEmpty) return;
    _commandHistory.insert(0, cmd);
    _historyIndex = -1;
    if (_commandHistory.length > 50) _commandHistory.removeLast();
    setState(() => _lines.add(TerminalLine.sent(cmd)));
    _telnet.sendCommand(cmd);
    _cursorTracker.onCommandSent(); // update cursor position
    _inputCtrl.clear();
    _inputFocus.requestFocus();
  }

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
        _inputCtrl.selection =
            TextSelection.fromPosition(TextPosition(offset: _inputCtrl.text.length));
      }
    });
  }

  void _clearTerminal() {
    setState(() => _lines.clear());
    _cursorTracker.reset(); // reset cursor to top-left
    _addSystemLine('Terminal cleared');
  }

  Future<void> _exportLogs() async {
    try {
      final content = _lines
          .map((l) => '[${_fmt(l.timestamp)}] ${l.text}')
          .join('\n');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/equvera_${DateTime.now().millisecondsSinceEpoch}.txt');
      await file.writeAsString(content);
      await Share.shareXFiles([XFile(file.path)],
          text: 'Equvera Terminal Log - ${widget.session.name}');
    } catch (e) {
      _addSystemLine('Export failed: $e');
    }
  }

  String _fmt(DateTime dt) =>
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

  @override
  Widget build(BuildContext context) {
    final ts = context.read<ThemeState>();
    return Scaffold(
      backgroundColor: ts.terminalBackground,
      appBar: _buildAppBar(ts),
      body: Column(
        children: [
          Expanded(
            child: TouchTerminal(
              lines: _lines,
              showTimestamps: _showTimestamps,
              cursorTracker: _cursorTracker,
              onTapMove: (bytes) {
                // Send the calculated arrow key sequence to the server
                _telnet.sendRaw(bytes);
              },
              onFontSizeChanged: (_) {},
            ),
          ),
          TouchToolbar(
            onKeyPressed: (bytes, label) {
              if (bytes.length == 1 && bytes[0] == 0x0D) {
                _sendCommand();
              } else {
                // Track arrow key presses so cursor tracker stays accurate
                if (label == '↑') _cursorTracker.onArrowKey('UP');
                if (label == '↓') _cursorTracker.onArrowKey('DOWN');
                if (label == '←') _cursorTracker.onArrowKey('LEFT');
                if (label == '→') _cursorTracker.onArrowKey('RIGHT');
                _telnet.sendRaw(bytes);
              }
            },
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _showInput ? _buildInputRow(ts) : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(ThemeState ts) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: _disconnect,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.session.name.toUpperCase(),
              style: GoogleFonts.rajdhani(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  letterSpacing: 2, color: ts.appPrimary)),
          StatusIndicator(state: _connState, label: _statusLabel()),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.access_time, size: 20),
          tooltip: 'Toggle Timestamps',
          onPressed: () => setState(() => _showTimestamps = !_showTimestamps),
          color: _showTimestamps ? ts.appPrimary : ts.appIconColor,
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
          color: ts.appSurfaceVariant,
          onSelected: (val) {
            if (val == 'disconnect') _disconnect();
            if (val == 'toggleInput') setState(() => _showInput = !_showInput);
            if (val == 'reconnect') _connect();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'toggleInput', child: Text('Toggle Input Bar')),
            const PopupMenuItem(value: 'reconnect', child: Text('Reconnect')),
            PopupMenuItem(
              value: 'disconnect',
              child: Text('Disconnect', style: TextStyle(color: ts.errorText)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputRow(ThemeState ts) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      decoration: BoxDecoration(
        color: ts.appSurface,
        border: Border(top: BorderSide(color: ts.appBorder)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text('\$',
                style: GoogleFonts.jetBrainsMono(
                    color: ts.appPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: TextField(
              controller: _inputCtrl,
              focusNode: _inputFocus,
              style: GoogleFonts.jetBrainsMono(
                  color: ts.appInputText, fontSize: ts.terminalFontSize),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                hintText: 'Type command...',
                hintStyle: TextStyle(color: ts.appBorder),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendCommand(),
            ),
          ),
          GestureDetector(
            onTap: () => _navigateHistory(true),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.arrow_upward, size: 18, color: ts.appIconColor),
            ),
          ),
          GestureDetector(
            onTap: () => _navigateHistory(false),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.arrow_downward, size: 18, color: ts.appIconColor),
            ),
          ),
          GestureDetector(
            onTap: _sendCommand,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _connState == svc.ConnectionState.connected
                    ? ts.appPrimaryFaint
                    : ts.appSurface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ts.appBorder),
              ),
              child: Text('SEND',
                  style: GoogleFonts.rajdhani(
                    color: _connState == svc.ConnectionState.connected
                        ? ts.appPrimary
                        : ts.appLabelText,
                    fontWeight: FontWeight.w700,
                    fontSize: 13, letterSpacing: 1,
                  )),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel() {
    switch (_connState) {
      case svc.ConnectionState.connected:    return 'CONNECTED';
      case svc.ConnectionState.connecting:   return 'CONNECTING';
      case svc.ConnectionState.reconnecting: return 'RECONNECTING';
      case svc.ConnectionState.error:        return 'ERROR';
      case svc.ConnectionState.disconnected: return 'OFFLINE';
    }
  }
}
