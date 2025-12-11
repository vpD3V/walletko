import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:walletko/screens/login_screen.dart';
import 'package:walletko/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WalletKo',
      theme: AppTheme.theme,
      home: const LoginScreen(), // Always start with the LoginScreen
    );
  }
}
