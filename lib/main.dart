// main.dart
// Application entry point.
// Sets up providers, initializes state, and renders the root widget.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'services/app_state.dart';
import 'services/theme_state.dart';
import 'screens/connection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize ThemeState early so we have colors before first frame
  final themeState = ThemeState();
  await themeState.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()..init()),
        ChangeNotifierProvider.value(value: themeState),
      ],
      child: const EquveraTerminalApp(),
    ),
  );
}

class EquveraTerminalApp extends StatelessWidget {
  const EquveraTerminalApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild MaterialApp whenever active theme changes
    final ts = context.watch<ThemeState>();

    // Update system UI bar colors to match theme
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
      ts.active.appBackground.computeLuminance() < 0.5
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarColor: ts.appBackground,
    ));

    return MaterialApp(
      title: 'Equvera Terminal',
      debugShowCheckedModeBanner: false,
      theme: ts.buildMaterialTheme(),
      home: const ConnectionScreen(),
    );
  }
}
