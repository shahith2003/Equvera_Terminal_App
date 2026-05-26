// main.dart
// Application entry point.
// Sets up providers, initializes state, and renders the root widget.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'services/app_state.dart';
import 'utils/app_theme.dart';
import 'screens/connection_screen.dart';

void main() async {
  // Ensure Flutter bindings are initialized before calling async code.
  WidgetsFlutterBinding.ensureInitialized();

  // Lock app to portrait orientation (standard for terminal apps on phones).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Set the system navigation bar color to match our dark theme.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(
    // ChangeNotifierProvider makes AppState available to all widgets.
    ChangeNotifierProvider(
      create: (_) => AppState()..init(), // Initialize on creation
      child: const EquveraTerminalApp(),
    ),
  );
}

class EquveraTerminalApp extends StatelessWidget {
  const EquveraTerminalApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch AppState for theme changes.
    final settings = context.watch<AppState>().settings;

    return MaterialApp(
      title: 'Equvera Terminal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(dark: settings.darkMode),
      home: const ConnectionScreen(),
    );
  }
}
