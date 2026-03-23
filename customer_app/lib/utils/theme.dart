import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:soapp/utils/design_tokens.dart';

// ============================================================
// SoApp Design System — Premium Retail Theme
// Clean, light theme (Blue & White)
// ============================================================

class AppColors {
  // ── Brand ──────────────────────────────────────────────────
  static const Color primary      = Color(0xFF1565C0); // Deep Blue
  static const Color primaryDark  = Color(0xFF0D47A1); 
  static const Color primaryLight = Color(0xFF1976D2); 
  static const Color accent       = Color(0xFFFF6D00); // Orange CTA
  
  // ── Backgrounds ────────────────────────────────────────────
  static const Color background    = Color(0xFFF8FAFC); // Off-white/slate
  static const Color surface       = Colors.white; // Pure white cards
  static const Color surfaceAlt    = Color(0xFFEEF2FF); // Light blue-tinted surface
  static const Color surfaceLight  = Colors.white;

  // ── Status ─────────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32); // Green
  static const Color error   = Color(0xFFD32F2F); // Red
  static const Color warning = Color(0xFFF57C00); // Orange
  static const Color secondary = Color(0xFF0A9F6E); 

  // ── Text ───────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF0F172A); // Almost black
  static const Color textSecondary = Color(0xFF475569); // Slate grey
  static const Color textMuted     = Color(0xFF94A3B8); // Light slate
  static const Color textOnPrimary = Colors.white;

  // ── Borders ────────────────────────────────────────────────
  static const Color border      = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFFCBD5E1);
  static const Color glassBorder = Colors.transparent;

  // ── Gradients ────────────────
  static const LinearGradient authGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [accent, Color(0xFFFF8F00)],
  );

  // ── Shadows ────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.04), // Soft shadow
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: primary.withOpacity(0.2), 
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 20,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
  ];

  static BoxDecoration get glassDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: cardShadow,
    border: Border.all(color: border, width: 1),
  );

  static BoxDecoration get darkGlassDecoration => glassDecoration;

  // backward compat aliases
  static const Color backgroundLight = background;
  static const Color textSlate900    = textPrimary;
  static const Color indigo          = primary;
  static const Color gradientPurple  = primaryLight;
}

class AppTextStyles {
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

  static TextStyle get price => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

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
      secondary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: AppColors.textOnPrimary,
      onSurface: AppColors.textPrimary,
    ),

    textTheme: TextTheme(
      displayLarge: AppTextStyles.display,
      titleLarge: AppTextStyles.heading,
      bodyLarge: AppTextStyles.body,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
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
        borderRadius: BorderRadius.circular(Radii.card),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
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
        borderRadius: BorderRadius.circular(Radii.input),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.input),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.input),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      hintStyle: AppTextStyles.caption.copyWith(fontSize: 14),
    ),
  );
}

class AppAnimations {
  static const Duration fast      = Duration(milliseconds: 200);
  static const Duration medium    = Duration(milliseconds: 300);
  static const Duration slow      = Duration(milliseconds: 500);
  static const Duration scanPulse = Duration(milliseconds: 1500);
  static const Curve defaultCurve = Curves.easeInOut;
}
