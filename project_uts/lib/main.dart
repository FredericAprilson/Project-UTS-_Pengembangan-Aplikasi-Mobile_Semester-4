import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/app_state.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppTheme.primaryColor,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const TermulatorApp());
}

class TermulatorApp extends StatefulWidget {
  const TermulatorApp({super.key});

  @override
  State<TermulatorApp> createState() => _TermulatorAppState();
}

class _TermulatorAppState extends State<TermulatorApp> {
  final _appStateData = AppStateData();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appStateData,
      builder: (ctx, _) {
        return AppState(
          data: _appStateData,
          child: MaterialApp(
            title: 'TERMULATOR',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: const LoginScreen(),
          ),
        );
      },
    );
  }
}