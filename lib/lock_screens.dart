import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final storage = const FlutterSecureStorage();
  final LocalAuthentication auth = LocalAuthentication();

  String pin = "";
  String? errorText;
  bool _canUseBiometric = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    bool canCheck = await auth.canCheckBiometrics;
    setState(() {
      _canUseBiometric = canCheck;
    });
  }

  Future<void> _checkPin() async {
    String? savedPin = await storage.read(key: 'app_pin');
    if (pin == savedPin) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      setState(() {
        errorText = "❌ Incorrect PIN";
        pin = "";
      });
    }
  }

  Future<void> _tryBiometric() async {
    try {
      bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Unlock with biometrics',
      );
      if (didAuthenticate) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (_) {}
  }

  void _addDigit(String digit) {
    if (pin.length < 4) {
      setState(() {
        pin += digit;
      });
      if (pin.length == 4) {
        _checkPin();
      }
    }
  }

  void _deleteDigit() {
    if (pin.isNotEmpty) {
      setState(() {
        pin = pin.substring(0, pin.length - 1);
      });
    }
  }

  Widget _buildPinBox(int index) {
    bool filled = index < pin.length;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 50,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: filled ? Colors.teal : Colors.black45,
          width: 2,
        ),
        boxShadow: [
          if (filled)
            BoxShadow(
              color: Colors.teal.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
        ],
      ),
      child: Center(
        child: filled
            ? const Icon(Icons.circle, size: 14, color: Colors.teal)
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildKey(String text, {IconData? icon, VoidCallback? onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(10),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white70, width: 1.2),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, color: Colors.white, size: 28)
              : Text(
            text,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/bg.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: Colors.black.withOpacity(0.45),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, size: 60, color: Colors.white),
                  const SizedBox(height: 20),
                  const Text(
                    "Enter PIN",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // PIN Boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) => _buildPinBox(i)),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ],
                  const SizedBox(height: 40),

                  // Custom Keypad
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildKey("1", onTap: () => _addDigit("1")),
                          _buildKey("2", onTap: () => _addDigit("2")),
                          _buildKey("3", onTap: () => _addDigit("3")),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildKey("4", onTap: () => _addDigit("4")),
                          _buildKey("5", onTap: () => _addDigit("5")),
                          _buildKey("6", onTap: () => _addDigit("6")),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildKey("7", onTap: () => _addDigit("7")),
                          _buildKey("8", onTap: () => _addDigit("8")),
                          _buildKey("9", onTap: () => _addDigit("9")),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 90), // Empty space
                          _buildKey("0", onTap: () => _addDigit("0")),
                          _buildKey("", icon: Icons.backspace, onTap: _deleteDigit),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Biometric Button
                  if (_canUseBiometric)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.withOpacity(0.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      onPressed: _tryBiometric,
                      icon: const Icon(Icons.fingerprint, size: 22),
                      label: const Text("Use Biometrics"),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
//hii kk