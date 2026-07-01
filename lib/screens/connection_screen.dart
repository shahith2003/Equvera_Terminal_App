// screens/connection_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/session_model.dart';
import '../services/app_state.dart';
import '../services/theme_state.dart';
import '../utils/validators.dart';
import '../widgets/session_card.dart';
import 'terminal_screen.dart';
import 'settings_screen.dart';
import 'logs_screen.dart';
import 'about_screen.dart';
import 'theme_manager_screen.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});
  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  final _nameCtrl = TextEditingController(text: 'New Session');
  final _hostCtrl = TextEditingController();
  final _portCtrl = TextEditingController(text: '23');
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  String _protocol = 'Telnet';
  bool _showForm = false;
  bool _obscurePass = true;
  String? _editingSessionId;

  final List<String> _protocols = ['Telnet', 'TCP Socket', 'SSH'];

  @override
  void dispose() {
    _nameCtrl.dispose(); _hostCtrl.dispose(); _portCtrl.dispose();
    _userCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  void _connectToSession(SessionModel session) {
    if (session.protocol == 'SSH') {
      _showSnackBar('SSH is not yet supported. Coming soon!', isError: true);
      return;
    }
    if (session.password.isNotEmpty) {
      _askPassword(session);
    } else {
      _goToTerminal(session);
    }
  }

  void _goToTerminal(SessionModel session) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => TerminalScreen(session: session)));
  }

  Future<void> _askPassword(SessionModel session) async {
    final controller = TextEditingController();
    bool obscure = true;
    String? errorText;
    final ts = context.read<ThemeState>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: ts.appSurfaceVariant,
          title: Row(children: [
            Icon(Icons.lock_outline, color: ts.appPrimary, size: 20),
            const SizedBox(width: 8),
            Text(session.name,
                style: TextStyle(color: ts.appInputText, fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter password to connect',
                  style: TextStyle(color: ts.appLabelText, fontSize: 13)),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                obscureText: obscure,
                autofocus: true,
                style: TextStyle(color: ts.appInputText),
                decoration: InputDecoration(
                  labelText: 'Password',
                  errorText: errorText,
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                    onPressed: () => setDialogState(() => obscure = !obscure),
                    color: ts.appIconColor,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (controller.text == session.password) {
                  Navigator.pop(ctx);
                  _goToTerminal(session);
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
    _goToTerminal(session);
  }

  Future<void> _saveSession() async {
    if (!_formKey.currentState!.validate()) return;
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
    await context.read<AppState>().saveSession(session);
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
    final ts = context.read<ThemeState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: ts.appSurfaceVariant,
        title: Text('Delete Session', style: TextStyle(color: ts.appInputText)),
        content: Text('Delete "$sessionName"?', style: TextStyle(color: ts.appLabelText)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: ts.errorText)),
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
    final ts = context.read<ThemeState>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? ts.errorText : ts.appPrimaryFaint,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ts = context.watch<ThemeState>();
    return Scaffold(
      backgroundColor: ts.appBackground,
      appBar: _buildAppBar(ts),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          if (appState.isLoading) {
            return Center(child: CircularProgressIndicator(color: ts.appPrimary));
          }
          return Column(
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _showForm ? _buildConnectionForm(ts) : const SizedBox.shrink(),
              ),
              Expanded(child: _buildSessionsList(appState.sessions, ts)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: ts.appPrimaryFaint,
        foregroundColor: ts.appPrimary,
        icon: Icon(_showForm ? Icons.close : Icons.add),
        label: Text(
          _showForm ? 'CLOSE' : 'NEW CONNECTION',
          style: GoogleFonts.rajdhani(fontWeight: FontWeight.w600, letterSpacing: 1.2),
        ),
      ),
    );
  }

  AppBar _buildAppBar(ThemeState ts) {
    return AppBar(
      title: Row(children: [
        Icon(Icons.terminal, color: ts.appPrimary, size: 22),
        const SizedBox(width: 8),
        const Text('EQUVERA TERMINAL',
          style: TextStyle(fontSize: 12, letterSpacing: 1),
        ),
      ]),
      actions: [
        IconButton(
          icon: const Icon(Icons.palette_outlined, size: 22),
          tooltip: 'Themes',
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ThemeManagerScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.article_outlined, size: 22),
          tooltip: 'Connection Logs',
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const LogsScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined, size: 22),
          tooltip: 'Settings',
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.info_outline, size: 22),
          tooltip: 'About',
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AboutScreen())),
        ),
      ],
    );
  }

  Widget _buildConnectionForm(ThemeState ts) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ts.appSurfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ts.appBorder),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editingSessionId != null ? 'EDIT SESSION' : 'NEW CONNECTION',
              style: TextStyle(color: ts.appPrimary, fontSize: 16,
                  fontWeight: FontWeight.w700, letterSpacing: 1.5),
            ),
            const SizedBox(height: 14),
            _buildField(ts, controller: _nameCtrl, label: 'Session Name',
                icon: Icons.bookmark_outline, validator: Validators.validateSessionName),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(flex: 3, child: _buildField(ts, controller: _hostCtrl,
                  label: 'Host / IP Address', icon: Icons.dns_outlined,
                  validator: Validators.validateHost, keyboardType: TextInputType.url)),
              const SizedBox(width: 10),
              Expanded(child: _buildField(ts, controller: _portCtrl, label: 'Port',
                  icon: Icons.numbers, validator: Validators.validatePort,
                  keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 10),
            _buildProtocolDropdown(ts),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _buildField(ts, controller: _userCtrl,
                  label: 'Username (optional)', icon: Icons.person_outline)),
              const SizedBox(width: 10),
              Expanded(child: _buildField(ts, controller: _passCtrl,
                  label: 'Password (optional)', icon: Icons.lock_outline,
                  obscureText: _obscurePass,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    color: ts.appIconColor, iconSize: 18,
                  ))),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: ElevatedButton.icon(
                onPressed: _connectFromForm,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('CONNECT'),
              )),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton.icon(
                onPressed: _saveSession,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('SAVE'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ts.appSurface,
                  side: BorderSide(color: ts.appBorder),
                ),
              )),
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
                    backgroundColor: ts.appSurface,
                    foregroundColor: ts.errorText,
                    side: BorderSide(color: ts.errorText.withAlpha(150)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField(ThemeState ts, {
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
      style: TextStyle(color: ts.appInputText, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildProtocolDropdown(ThemeState ts) {
    return DropdownButtonFormField<String>(
      initialValue: _protocol,
      onChanged: (val) {
        if (val == null) return;
        setState(() {
          _protocol = val;
          _portCtrl.text = AppUtils.defaultPort(val).toString();
        });
      },
      dropdownColor: ts.appSurfaceVariant,
      style: TextStyle(color: ts.appInputText, fontSize: 14),
      decoration: const InputDecoration(
        labelText: 'Protocol',
        prefixIcon: Icon(Icons.cable, size: 18),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: _protocols.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
    );
  }

  Widget _buildSessionsList(List<SessionModel> sessions, ThemeState ts) {
    if (sessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dns_outlined, size: 54, color: ts.appBorder),
            const SizedBox(height: 16),
            Text('No saved sessions',
                style: TextStyle(color: ts.appPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Tap + NEW CONNECTION to add one',
                style: TextStyle(color: ts.appLabelText, fontSize: 13)),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text('SAVED SESSIONS',
              style: TextStyle(color: ts.appLabelText, fontSize: 11, letterSpacing: 1.5)),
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
