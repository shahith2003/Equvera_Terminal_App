// screens/connection_screen.dart
// The main home screen: shows saved sessions and the new-connection form.
// Users can connect to existing sessions or create a new one.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/session_model.dart';
import '../services/app_state.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';
// AppUtils is defined in validators.dart
import '../widgets/session_card.dart';
import 'terminal_screen.dart';
import 'settings_screen.dart';
import 'logs_screen.dart';
import 'about_screen.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  // Form field controllers
  final _nameCtrl    = TextEditingController(text: 'New Session');
  final _hostCtrl    = TextEditingController();
  final _portCtrl    = TextEditingController(text: '23');
  final _userCtrl    = TextEditingController();
  final _passCtrl    = TextEditingController();

  String _protocol = 'Telnet';
  bool _showForm = false;   // Toggle new-connection form visibility
  bool _obscurePass = true;
  String? _editingSessionId; // Non-null when editing an existing session

  final List<String> _protocols = ['Telnet', 'TCP Socket', 'SSH'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // ─── Navigation ──────────────────────────────────────────────────────────────

  void _connectToSession(SessionModel session) {
    if (session.protocol == 'SSH') {
      _showSnackBar('SSH is not yet supported. Coming soon!', isError: true);
      return;
    }
    if (session.password.isNotEmpty) {
      _askPassword(session);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TerminalScreen(session: session)),
      );
    }
  }

  Future<void> _askPassword(SessionModel session) async {
    final controller = TextEditingController();
    bool obscure = true;
    String? errorText;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceVariant,
          title: Row(
            children: [
              Icon(Icons.lock_outline, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                session.name,
                style: TextStyle(
                  color: AppColors.inputText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter password to connect',
                style: TextStyle(color: AppColors.labelText, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                obscureText: obscure,
                autofocus: true,
                style: const TextStyle(color: AppColors.inputText),
                decoration: InputDecoration(
                  labelText: 'Password',
                  errorText: errorText,
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 18,
                    ),
                    onPressed: () => setDialogState(() => obscure = !obscure),
                    color: AppColors.iconColor,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text == session.password) {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TerminalScreen(session: session),
                    ),
                  );
                } else {
                  setDialogState(() => errorText = 'Incorrect password');
                }
              },
              child: const Text('CONNECT'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  void _connectFromForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_protocol == 'SSH') {
      _showSnackBar('SSH is not yet supported. Coming soon!', isError: true);
      return;
    }

    final session = SessionModel(
      id: _editingSessionId ?? _uuid.v4(),
      name: _nameCtrl.text.trim(),
      host: _hostCtrl.text.trim(),
      port: int.parse(_portCtrl.text.trim()),
      protocol: _protocol,
      username: _userCtrl.text.trim(),
      password: _passCtrl.text,
      createdAt: DateTime.now(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TerminalScreen(session: session),
      ),
    );
  }

  // ─── Session actions ─────────────────────────────────────────────────────────

  Future<void> _saveSession() async {
    if (!_formKey.currentState!.validate()) return;
    final appState = context.read<AppState>();
    final session = SessionModel(
      id: _editingSessionId ?? _uuid.v4(),
      name: _nameCtrl.text.trim(),
      host: _hostCtrl.text.trim(),
      port: int.parse(_portCtrl.text.trim()),
      protocol: _protocol,
      username: _userCtrl.text.trim(),
      password: _passCtrl.text,
      createdAt: DateTime.now(),
    );
    await appState.saveSession(session);
    _showSnackBar('Session "${session.name}" saved');
    _resetForm();
  }

  void _editSession(SessionModel session) {
    setState(() {
      _showForm = true;
      _editingSessionId = session.id;
      _nameCtrl.text = session.name;
      _hostCtrl.text = session.host;
      _portCtrl.text = session.port.toString();
      _userCtrl.text = session.username;
      _passCtrl.text = session.password;
      _protocol = session.protocol;
    });
  }

  Future<void> _deleteSession(String sessionId, String sessionName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceVariant,
        title: Text('Delete Session',
            style: GoogleFonts.rajdhani(color: AppColors.inputText)),
        content: Text('Delete "$sessionName"?',
            style: const TextStyle(color: AppColors.labelText)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.errorText)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AppState>().deleteSession(sessionId);
      _showSnackBar('Session deleted');
      _resetForm();
    }
  }

  void _resetForm() {
    setState(() {
      _showForm = false;
      _editingSessionId = null;
      _nameCtrl.text = 'New Session';
      _hostCtrl.clear();
      _portCtrl.text = '23';
      _userCtrl.clear();
      _passCtrl.clear();
      _protocol = 'Telnet';
    });
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.errorText : AppColors.primaryFaint,
      duration: const Duration(seconds: 3),
    ));
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          if (appState.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          return Column(
            children: [
              // ── Connection form (collapsible) ──────────────────────────────
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _showForm ? _buildConnectionForm() : const SizedBox.shrink(),
              ),
              // ── Sessions list ──────────────────────────────────────────────
              Expanded(
                child: _buildSessionsList(appState.sessions),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: AppColors.primaryFaint,
        foregroundColor: AppColors.primary,
        icon: Icon(_showForm ? Icons.close : Icons.add),
        label: Text(
          _showForm ? 'CLOSE' : 'NEW CONNECTION',
          style: GoogleFonts.rajdhani(
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Row(
        children: [
          Icon(Icons.terminal, color: AppColors.primary, size: 22),
          SizedBox(width: 8),
          Text('EQUVERA TERMINAL'),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.article_outlined),
          tooltip: 'Connection Logs',
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const LogsScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'About',
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AboutScreen())),
        ),
      ],
    );
  }

  Widget _buildConnectionForm() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section heading
            Text(
              _editingSessionId != null ? 'EDIT SESSION' : 'NEW CONNECTION',
              style: AppTheme.headingStyle(),
            ),
            const SizedBox(height: 14),

            // Session Name
            _buildField(
              controller: _nameCtrl,
              label: 'Session Name',
              icon: Icons.bookmark_outline,
              validator: Validators.validateSessionName,
            ),
            const SizedBox(height: 10),

            // Host and Port on same row
            Row(children: [
              Expanded(
                flex: 3,
                child: _buildField(
                  controller: _hostCtrl,
                  label: 'Host / IP Address',
                  icon: Icons.dns_outlined,
                  validator: Validators.validateHost,
                  keyboardType: TextInputType.url,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: _buildField(
                  controller: _portCtrl,
                  label: 'Port',
                  icon: Icons.numbers,
                  validator: Validators.validatePort,
                  keyboardType: TextInputType.number,
                ),
              ),
            ]),
            const SizedBox(height: 10),

            // Protocol dropdown
            _buildProtocolDropdown(),
            const SizedBox(height: 10),

            // Username + Password
            Row(children: [
              Expanded(
                child: _buildField(
                  controller: _userCtrl,
                  label: 'Username (optional)',
                  icon: Icons.person_outline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildField(
                  controller: _passCtrl,
                  label: 'Password (optional)',
                  icon: Icons.lock_outline,
                  obscureText: _obscurePass,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                    color: AppColors.iconColor,
                    iconSize: 18,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 16),

            // Action buttons row
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _connectFromForm,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('CONNECT'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saveSession,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('SAVE'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ]),
            if (_editingSessionId != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _deleteSession(_editingSessionId!, _nameCtrl.text),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('DELETE SESSION'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.errorText,
                    side: BorderSide(color: AppColors.errorText.withAlpha(150)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(color: AppColors.inputText, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        suffixIcon: suffixIcon,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildProtocolDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _protocol,
      onChanged: (val) {
        if (val == null) return;
        setState(() {
          _protocol = val;
          _portCtrl.text = AppUtils.defaultPort(val).toString();
        });
      },
      dropdownColor: AppColors.surfaceVariant,
      style: const TextStyle(color: AppColors.inputText, fontSize: 14),
      decoration: const InputDecoration(
        labelText: 'Protocol',
        prefixIcon: Icon(Icons.cable, size: 18),
        contentPadding:
        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: _protocols.map((p) {
        return DropdownMenuItem(
          value: p,
          child: Text(p),
        );
      }).toList(),
    );
  }

  Widget _buildSessionsList(List<SessionModel> sessions) {
    if (sessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.dns_outlined, size: 54, color: AppColors.border),
            const SizedBox(height: 16),
            Text('No saved sessions', style: AppTheme.headingStyle()),
            const SizedBox(height: 6),
            const Text(
              'Tap + NEW CONNECTION to add one',
              style: TextStyle(color: AppColors.labelText, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text('SAVED SESSIONS', style: AppTheme.labelStyle()),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: sessions.length,
            itemBuilder: (context, i) {
              final session = sessions[i];
              return SessionCard(
                session: session,
                onConnect: () => _connectToSession(session),
                onEdit: () => _editSession(session),
              );
            },
          ),
        ),
      ],
    );
  }
}
