// services/telnet_service.dart
// Handles all TCP/Telnet network communication.
// Connects to a server, sends commands, and streams received data.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

/// Connection states for the terminal.
enum ConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

/// Callback types for external listeners.
typedef DataCallback = void Function(String data);
typedef StateCallback = void Function(ConnectionState state, String message);

class TelnetService {
  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;

  // Callbacks set by the terminal screen
  DataCallback? onDataReceived;
  StateCallback? onStateChanged;

  ConnectionState _state = ConnectionState.disconnected;
  ConnectionState get state => _state;

  bool _autoReconnect = false;
  int _reconnectDelaySec = 5;
  String? _lastHost;
  int? _lastPort;
  Timer? _reconnectTimer;

  // ─── CONNECT ─────────────────────────────────────────────────────────────────

  /// Connect to a Telnet/TCP server.
  /// [host] - IP address or hostname
  /// [port] - TCP port number
  /// [timeoutSec] - seconds before connection attempt fails
  Future<bool> connect({
    required String host,
    required int port,
    int timeoutSec = 10,
    bool autoReconnect = false,
    int reconnectDelaySec = 5,
  }) async {
    // Save params for potential reconnect
    _lastHost = host;
    _lastPort = port;
    _autoReconnect = autoReconnect;
    _reconnectDelaySec = reconnectDelaySec;

    _setState(ConnectionState.connecting, 'Connecting to $host:$port...');

    try {
      // Attempt TCP connection with timeout
      _socket = await Socket.connect(
        host,
        port,
        timeout: Duration(seconds: timeoutSec),
      );

      _setState(ConnectionState.connected, 'Connected to $host:$port');

      // Listen for incoming data from the server
      _subscription = _socket!.listen(
        _onData,
        onError: _onSocketError,
        onDone: _onSocketDone,
        cancelOnError: false,
      );

      // Configure socket options for low-latency terminal use
      _socket!.setOption(SocketOption.tcpNoDelay, true);

      return true;
    } on SocketException catch (e) {
      _setState(ConnectionState.error, 'Connection failed: ${e.message}');
      _scheduleReconnect();
      return false;
    } on TimeoutException {
      _setState(ConnectionState.error, 'Connection timed out after ${timeoutSec}s');
      _scheduleReconnect();
      return false;
    } catch (e) {
      _setState(ConnectionState.error, 'Unexpected error: $e');
      return false;
    }
  }

  // ─── SEND ─────────────────────────────────────────────────────────────────────

  /// Send a text command to the server (adds \r\n line ending).
  void sendCommand(String command) {
    if (_socket == null || _state != ConnectionState.connected) return;
    try {
      // Telnet uses \r\n as line terminator
      _socket!.write('$command\r\n');
    } catch (e) {
      _setState(ConnectionState.error, 'Send failed: $e');
    }
  }

  /// Send raw bytes to the server (useful for special key sequences).
  void sendRaw(List<int> bytes) {
    if (_socket == null || _state != ConnectionState.connected) return;
    try {
      _socket!.add(bytes);
    } catch (e) {
      _setState(ConnectionState.error, 'Send failed: $e');
    }
  }

  // ─── DISCONNECT ──────────────────────────────────────────────────────────────

  /// Gracefully close the connection.
  Future<void> disconnect() async {
    _autoReconnect = false; // Prevent reconnect on manual disconnect
    _reconnectTimer?.cancel();
    await _subscription?.cancel();
    await _socket?.close();
    _socket = null;
    _setState(ConnectionState.disconnected, 'Disconnected');
  }

  // ─── PRIVATE ─────────────────────────────────────────────────────────────────

  /// Called when raw bytes arrive from the server.
  void _onData(Uint8List data) {
    final cleaned = _stripTelnetIAC(data);
    if (cleaned.isNotEmpty) {
      onDataReceived?.call(cleaned);
    }
  }

  /// Detects whether a chunk of terminal data contains a "clear screen"
  /// ANSI sequence, which menu-based servers send before redrawing.
  static bool containsClearScreen(String data) {
    // Common clear-screen / cursor-home sequences:
    // ESC [ 2 J  -> clear entire screen
    // ESC [ H    -> cursor to home position
    // ESC c      -> full reset (some servers use this)
    return data.contains('\x1b[2J') ||
        data.contains('\x1b[H') ||
        data.contains('\x1bc') ||
        data.contains('\x1b[3J');
  }

  /// Strip Telnet control sequences (IAC negotiations).
  /// Telnet wraps option negotiation in 3-byte sequences: IAC DO/DONT/WILL/WONT OPTION
  String _stripTelnetIAC(Uint8List data) {
    final buffer = StringBuffer();
    int i = 0;
    while (i < data.length) {
      final byte = data[i];
      if (byte == 255) {
        // IAC - skip next 2 bytes (command + option)
        i += 3;
        continue;
      }
      // Only include printable ASCII and common control chars
      if (byte >= 32 || byte == 10 || byte == 13 || byte == 8) {
        buffer.writeCharCode(byte);
      }
      i++;
    }
    return buffer.toString();
  }

  void _onSocketError(Object error) {
    _setState(ConnectionState.error, 'Socket error: $error');
    _scheduleReconnect();
  }

  void _onSocketDone() {
    if (_state == ConnectionState.connected) {
      _setState(ConnectionState.disconnected, 'Server closed the connection');
      _scheduleReconnect();
    }
  }

  void _setState(ConnectionState newState, String message) {
    _state = newState;
    onStateChanged?.call(newState, message);
  }

  void _scheduleReconnect() {
    if (!_autoReconnect || _lastHost == null || _lastPort == null) return;
    _reconnectTimer?.cancel();
    _setState(ConnectionState.reconnecting,
        'Reconnecting in $_reconnectDelaySec seconds...');
    _reconnectTimer = Timer(Duration(seconds: _reconnectDelaySec), () {
      connect(
        host: _lastHost!,
        port: _lastPort!,
        autoReconnect: _autoReconnect,
        reconnectDelaySec: _reconnectDelaySec,
      );
    });
  }

  /// Clean up resources.
  void dispose() {
    _reconnectTimer?.cancel();
    disconnect();
  }
}
