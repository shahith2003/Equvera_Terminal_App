// widgets/status_indicator.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/telnet_service.dart' as svc;
import '../services/theme_state.dart';

class StatusIndicator extends StatefulWidget {
  final svc.ConnectionState state;
  final String label;
  const StatusIndicator({super.key, required this.state, required this.label});
  @override
  State<StatusIndicator> createState() => _StatusIndicatorState();
}

class _StatusIndicatorState extends State<StatusIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Color _stateColor(ThemeState ts) {
    switch (widget.state) {
      case svc.ConnectionState.connected:    return ts.statusConnected;
      case svc.ConnectionState.connecting:
      case svc.ConnectionState.reconnecting: return ts.statusConnecting;
      case svc.ConnectionState.error:        return ts.statusError;
      case svc.ConnectionState.disconnected: return ts.statusDisconnected;
    }
  }

  bool get _shouldBlink =>
      widget.state == svc.ConnectionState.connecting ||
          widget.state == svc.ConnectionState.reconnecting;

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    final color = _stateColor(ts);
    final dot = Container(
      width: 8, height: 8,
      decoration: BoxDecoration(
        color: color, shape: BoxShape.circle,
        boxShadow: [
          if (widget.state == svc.ConnectionState.connected)
            BoxShadow(color: color.withAlpha(150), blurRadius: 6),
        ],
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _shouldBlink ? FadeTransition(opacity: _opacity, child: dot) : dot,
        const SizedBox(width: 6),
        Text(widget.label,
            style: TextStyle(color: color, fontSize: 11,
                fontWeight: FontWeight.w600, letterSpacing: 1.2)),
      ],
    );
  }
}
