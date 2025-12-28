// ============================================================
// main.dart - App Entry Point
// ============================================================
// SoApp - Tap. Connect. Done.
// A smarter way to network with NFC technology
// ============================================================

import 'package:flutter/material.dart';
import 'screens/landing_page.dart';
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
      
      // Dark theme for premium feel
      theme: AppTheme.darkTheme,
      
      debugShowCheckedModeBanner: false,
      
      // Start with landing page for web
      home: const LandingPage(),
    );
  }
}
