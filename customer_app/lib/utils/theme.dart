import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:soapp/utils/design_tokens.dart';

// ============================================================
// SoApp Design System — Premium Retail Theme
// ============================================================
// Brand palette harmonized with logo (Blue → Cyan lightning bolt)
// Deep Blue primary + Cyan accent gradient
// ============================================================

class AppColors {
  // ── Brand ──────────────────────────────────────────────────
  static const Color primary      = Color(0xFF1565C0); // Blue 800
  static const Color primaryDark  = Color(0xFF0D47A1); // Blue 900
  static const Color primaryLight = Color(0xFF42A5F5); // Blue 400
  static const Color accent       = Color(0xFF00BCD4); // Cyan 500
  static const Color accentLight  = Color(0xFF26C6DA); // Cyan 400

  // ── Backgrounds ────────────────────────────────────────────
  static const Color background    = Color(0xFFF8FAFC); // Slate 50 (off-white)
  static const Color surface       = Color(0xFFFFFFFF); // White cards
  static const Color surfaceAlt    = Color(0xFFF1F5F9); // Slate 100
  static const Color surfaceLight  = Color(0xFFF8FAFC); // Slate 50

  // ── Status ─────────────────────────────────────────────────
  static const Color success = Color(0xFF0A9F6E);
  static const Color error   = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color secondary = Color(0xFF0A9F6E); // backward compat

  // ── Text ───────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF1E293B); // Slate 800
  static const Color textSecondary = Color(0xFF64748B); // Slate 500
  static const Color textMuted     = Color(0xFF94A3B8); // Slate 400
  static const Color textOnPrimary = Colors.white;

  // ── Borders ────────────────────────────────────────────────
  static const Color border      = Color(0xFFE2E8F0); // Slate 200
  static const Color inputBorder = Color(0xFFCBD5E1); // Slate 300
  static const Color glassBorder = Colors.white54;

  // ── Auth gradient (deep blue → dark) ──────────────────────
  static const LinearGradient authGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1565C0), // Blue 800
      Color(0xFF0D47A1), // Blue 900
      Color(0xFF0A1628), // Near-black blue
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // ── Button gradient (blue → cyan, matching logo bolt) ─────
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF1565C0), // Blue 800
      Color(0xFF00ACC1), // Cyan 600
    ],
  );

  // ── Shadows ────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: primary.withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.3),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  // backward compat aliases
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color textSlate900    = Color(0xFF0F172A);
  static const Color indigo          = Color(0xFF1565C0);
  static const Color gradientPurple  = Color(0xFF00BCD4); // now maps to cyan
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
      onPrimary: Colors.white,
      onSurface: AppColors.textPrimary,
      // ignore deprecated 'background' — kept for compat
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
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textMuted,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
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
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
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
