import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


import 'mainscreen.dart';
import 'setpinscreen.dart';
import 'setting.dart';
import 'unlock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create secure storage
  const storage = FlutterSecureStorage();

  // Check if a PIN is already set
  String? savedPin = await storage.read(key: 'app_pin');

  runApp(PasskeyApp(isPinSet: savedPin != null));
}

class PasskeyApp extends StatelessWidget {
  final bool isPinSet;
  const PasskeyApp({super.key, required this.isPinSet});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Passkey',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      // First screen depends on whether PIN exists
      home: isPinSet ? const UnlockScreen() : const SetPinScreen(),
      routes: {
        '/home': (context) => const MainScreen(),
        '/set-pin': (context) => const SetPinScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/unlock': (context) => const UnlockScreen(),
      },
    );
  }
}
