import 'package:flutter/material.dart';
import 'package:which_port/theme/apptheme.dart';

import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProcessApp());
}

class ProcessApp extends StatefulWidget {
  const ProcessApp({super.key});

  @override
  State<ProcessApp> createState() => _ProcessAppState();
}

class _ProcessAppState extends State<ProcessApp> {
  final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, value, child) {
        return MaterialApp(
          title: 'Process Manager',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeNotifier.value,
          home: HomeScreen(themeNotifier: themeNotifier),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  @override
  void dispose() {
    themeNotifier.dispose();
    super.dispose();
  }
}
