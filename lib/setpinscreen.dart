import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final storage = const FlutterSecureStorage();

  String newPin = "";
  String confirmPin = "";
  String? errorText;
  int step = 0; // 0 = new pin, 1 = confirm pin

  Future<void> _savePin() async {
    await storage.write(key: 'app_pin', value: newPin);
    Navigator.pushReplacementNamed(context, '/unlock');
  }

  void _onKeyTap(String val) {
    setState(() {
      String active = step == 0 ? newPin : confirmPin;

      if (val == "back") {
        if (active.isNotEmpty) {
          active = active.substring(0, active.length - 1);
        }
      } else {
        if (active.length < 4) {
          active += val;
        }
      }

      if (step == 0) {
        newPin = active;
        if (newPin.length == 4) {
          step = 1;
        }
      } else {
        confirmPin = active;
        if (confirmPin.length == 4) {
          if (confirmPin == newPin) {
            _savePin();
          } else {
            errorText = "PINs do not match!";
            confirmPin = "";
          }
        }
      }
    });
  }

  Widget _buildPinBox(int index, String value) {
    bool filled = index < value.length;
    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black54, width: 1.5),
      ),
      child: Center(
        child: filled
            ? const Icon(Icons.circle, size: 16, color: Colors.black)
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildKey(String text, {IconData? icon}) {
    return InkWell(
      onTap: () => _onKeyTap(text),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 70,
        height: 70,
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 28)
            : Text(
          text,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String activeValue = step == 0 ? newPin : confirmPin;
    String title = step == 0 ? "Set a 4-Digit PIN" : "Confirm PIN";

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Set PIN"),
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/bg.jpg", fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withOpacity(0.35)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  color: Colors.white.withOpacity(0.7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (i) => _buildPinBox(i, activeValue)),
                        ),
                        const SizedBox(height: 10),
                        if (errorText != null)
                          Text(errorText!,
                              style: const TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Custom Keypad
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildKey("1"),
                        _buildKey("2"),
                        _buildKey("3"),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildKey("4"),
                        _buildKey("5"),
                        _buildKey("6"),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildKey("7"),
                        _buildKey("8"),
                        _buildKey("9"),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 70),
                        _buildKey("0"),
                        _buildKey("back", icon: Icons.backspace),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
