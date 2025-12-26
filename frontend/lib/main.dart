// ============================================================
// main.dart - App Entry Point
// ============================================================
// SoApp - Scan. Shop. Simplify.
// Dark theme only
// ============================================================

import 'package:flutter/material.dart';
import 'screens/signup_screen.dart';
import 'utils/theme.dart';

// ============================================================
// MAIN FUNCTION - App starts here
// ============================================================
void main() {
  runApp(const SoApp());
}

// ============================================================
// SOAPP - Root widget
// ============================================================
class SoApp extends StatelessWidget {
  const SoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoApp',
      
      // Dark theme only
      theme: AppTheme.darkTheme,
      
      debugShowCheckedModeBanner: false,
      home: const SignupScreen(),
    );
  }
}
