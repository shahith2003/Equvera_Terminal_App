// widgets/status_indicator.dart
// A small blinking dot that shows the current connection state.

import 'package:flutter/material.dart';
import '../services/telnet_service.dart' as svc;
import '../utils/app_theme.dart';

class StatusIndicator extends StatefulWidget {
  final svc.ConnectionState state;
  final String label;

  const StatusIndicator({
    super.key,
    required this.state,
    required this.label,
  });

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
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _stateColor() {
    switch (widget.state) {
      case svc.ConnectionState.connected:
        return AppColors.statusConnected;
      case svc.ConnectionState.connecting:
      case svc.ConnectionState.reconnecting:
        return AppColors.statusConnecting;
      case svc.ConnectionState.error:
        return AppColors.statusError;
      case svc.ConnectionState.disconnected:
        return AppColors.statusDisconnected;
    }
  }

  bool get _shouldBlink =>
      widget.state == svc.ConnectionState.connecting ||
          widget.state == svc.ConnectionState.reconnecting;

  @override
  Widget build(BuildContext context) {
    final color = _stateColor();
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          if (widget.state == svc.ConnectionState.connected)
            BoxShadow(color: color.withAlpha(150), blurRadius: 6),
        ],
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _shouldBlink
            ? FadeTransition(opacity: _opacity, child: dot)
            : dot,
        const SizedBox(width: 6),
        Text(
          widget.label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}
