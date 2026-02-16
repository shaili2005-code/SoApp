import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:soapp/utils/design_tokens.dart';

// ============================================================
// SoApp Design System - Vibrant Retail Theme
// ============================================================
// fast, friendly, product-first design.
// Inspired by Swiggy/Blinkit.
// ============================================================

class AppColors {
  // Core Backgrounds
  static const Color background = Color(0xFFFFFFFF); // Pure White
  static const Color surface = Color(0xFFFFFFFF); // White Cards
  static const Color surfaceAlt = Color(0xFFF3F4F6); // Light Grey for sections (Gray 100)
  static const Color surfaceLight = Color(0xFFF9FAFB); // Very Light Grey (Gray 50)
  
  // Accents
  static const Color primary = Color(0xFFFC8019); // Swiggy Orange
  static const Color primaryDark = Color(0xFFE6700C); // Darker Orange
  static const Color secondary = Color(0xFF0A9F6E); // Green for Success/Price
  static const Color gradientPurple = Color(0xFF8B5CF6); // Purple for gradients
  
  // Status
  static const Color success = Color(0xFF0A9F6E); // Green
  static const Color error = Color(0xFFEF4444); // Red
  static const Color warning = Color(0xFFF59E0B); // Amber
  
  // Text
  static const Color textPrimary = Color(0xFF1F2937); // Gray 800 - High Contrast
  static const Color textSecondary = Color(0xFF6B7280); // Gray 500 - Subtitles
  static const Color textMuted = Color(0xFF9CA3AF); // Gray 400 - Hints
  static const Color textOnPrimary = Colors.white;

  // Borders & Dividers
  static const Color border = Color(0xFFE5E7EB); // Gray 200
  static const Color inputBorder = Color(0xFFD1D5DB); // Gray 300
  static const Color glassBorder = Colors.white54; // Glassmorphism border
  
  // Shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04), // Fixed deprecation
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.3), // Fixed deprecation
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
  
  // Solid "gradient" fallback — used by AnimatedButton to avoid gradient code path
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [primary, primary],
  );

  // Missing colors found by analyze
  static const Color backgroundLight = Color(0xFFF9FAFB); // Same as surfaceLight
  static const Color textSlate900 = Color(0xFF0F172A); // Dark slate
  static const Color indigo = Color(0xFF6366F1); // Indigo 500
}

class AppTextStyles {
  // Headings
  static TextStyle get display => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle get heading => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get subheading => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Body
  static TextStyle get body => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.4,
  );
  
  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
  
  // Utilities
  static TextStyle get price => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get button => GoogleFonts.inter(
    fontSize: 15, 
    fontWeight: FontWeight.w600, 
    color: Colors.white
  );

  // Missing styles found by analyze
  static TextStyle get link => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  static TextStyle get footer => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textMuted,
  );

  static TextStyle get logo => GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
}

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light, 
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSurface: AppColors.textPrimary,
      background: AppColors.background,
    ),

    textTheme: TextTheme(
      displayLarge: AppTextStyles.display,
      titleLarge: AppTextStyles.heading,
      bodyLarge: AppTextStyles.body,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      titleTextStyle: AppTextStyles.heading,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), // 16px radius
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textMuted,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, ComponentSize.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        textStyle: AppTextStyles.button,
      ),
    ),
    
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      hintStyle: AppTextStyles.caption.copyWith(fontSize: 14),
    ),
  );
}

class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration scanPulse = Duration(milliseconds: 1500);
  static const Curve defaultCurve = Curves.easeInOut;
}
