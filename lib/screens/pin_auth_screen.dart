import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:walletko/screens/main_screen.dart';
import 'package:walletko/screens/re_authenticate_screen.dart';

class PinAuthScreen extends StatefulWidget {
  const PinAuthScreen({super.key});

  @override
  State<PinAuthScreen> createState() => _PinAuthScreenState();
}

class _PinAuthScreenState extends State<PinAuthScreen> {
  final _pinController = TextEditingController();
  String? _errorMessage;
  bool _isLoading = false;
  final LocalAuthentication auth = LocalAuthentication();
  bool _canCheckBiometrics = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    bool canCheckBiometrics;
    try {
      canCheckBiometrics = await auth.canCheckBiometrics;
    } catch (e) {
      canCheckBiometrics = false;
    }
    if (mounted) {
      setState(() {
        _canCheckBiometrics = canCheckBiometrics;
      });
      if (_canCheckBiometrics) {
        _authenticateWithBiometrics();
      }
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint or face to unlock WalletKo',
      );
    } catch (e) {
      // Handle error
    }
    if (mounted) {
      if (authenticated) {
        _navigateToMainScreen();
      } else {
        setState(() {
          _errorMessage = 'Biometric authentication failed. Please enter PIN.';
        });
      }
    }
  }

  Future<void> _verifyPin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      final userData = userDoc.data();

      if (userData == null || !userData.containsKey('pin')) {
        setState(() {
          _errorMessage = 'No PIN set for this account. Please re-register.';
        });
        return;
      }

      final correctPin = userData['pin'];

      if (_pinController.text == correctPin) {
        _navigateToMainScreen();
      } else {
        setState(() {
          _errorMessage = 'Incorrect PIN. Please try again.';
        });
        _pinController.clear();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Could not verify PIN. Please check your internet connection.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleForgotPin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ReAuthenticateScreen()),
    );
  }

  void _navigateToMainScreen() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter Your PIN', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextField(
                controller: _pinController,
                decoration: InputDecoration(
                  labelText: '6-Digit PIN',
                  border: const OutlineInputBorder(),
                  errorText: _errorMessage,
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 12),
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: _verifyPin,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Unlock'),
                ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_canCheckBiometrics)
                    TextButton.icon(
                      onPressed: _authenticateWithBiometrics,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Use Biometrics'),
                    )
                  else
                    const SizedBox(), // Placeholder to keep alignment
                  TextButton(
                    onPressed: _handleForgotPin,
                    child: const Text('Forgot PIN?'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
