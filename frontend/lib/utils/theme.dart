// ============================================================
// theme.dart - SoApp Premium Theme Configuration
// ============================================================
// Dynamic, beautiful design with:
// - Vibrant gradient colors (purple → cyan → teal)
// - Glassmorphism support
// - Premium Google Fonts typography
// - Animation configurations
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// AppColors - Vibrant, dynamic color palette
/// 
/// Inspired by so-app.tech:
/// - Gradient: Purple/Pink → Cyan/Teal
/// - Glassmorphism with semi-transparent surfaces
/// - Glowing accent effects
class AppColors {
  // ============ GRADIENT COLORS ============
  static const Color gradientStart = Color(0xFF8B5CF6);      // Purple
  static const Color gradientMiddle = Color(0xFF00D4FF);     // Cyan
  static const Color gradientEnd = Color(0xFF00E676);        // Emerald Green (Trio mix)
  static const Color gradientPink = Color(0xFFEC4899);       // Pink accent
  static const Color gradientPurple = Color(0xFF8B5CF6);     // Purple accent
  
  // ============ PRIMARY COLORS (Restored Vibrant Theme) ============
  static const Color primary = Color(0xFF00D4FF);            // Vibrant Cyan from Landing
  static const Color primaryLight = Color(0xFF40DDFF);       // Lighter Cyan
  static const Color primaryDark = Color(0xFF00B0D4);        // Darker Cyan
  static const Color secondary = Color(0xFF8B5CF6);          // Electric Purple
  
  // ============ BACKGROUND COLORS ============
  static const Color background = Color(0xFF0F0F23);         // Deep dark blue
  static const Color backgroundLight = Color(0xFF1A1A2E);    // Slightly lighter
  
  // ============ GLASSMORPHISM COLORS ============
  static const Color glassBackground = Color(0x1AFFFFFF);    // 10% white
  static const Color glassBorder = Color(0x4DFFFFFF);        // 30% white - MORE VISIBLE
  static const Color glassHighlight = Color(0x1AFFFFFF);     // 10% white
  static const Color surface = Color(0xFF16213E);            // Card background
  static const Color surfaceLight = Color(0xFF1F2B4D);       // Input background
  
  // ============ TEXT COLORS (SUPER VIBRANT) ============
  static const Color textPrimary = Color(0xFFFFFFFF);        // Pure bright white
  static const Color textSecondary = Color(0xFFE2E8F0);      // Bright silver-white
  static const Color textMuted = Color(0xFF94A3B8);          // Visible soft gray
  static const Color textAccent = Color(0xFF22D3EE);         // Bright cyan accent
  static const Color textGlow = Color(0xFF38BDF8);           // Sky blue glow
  
  // ============ INPUT FIELD COLORS ============
  static const Color inputBorder = Color(0xFF4A5568);        // BRIGHTER visible border
  static const Color inputFocusBorder = Color(0xFF22D3EE);   // Bright cyan when focused
  static const Color inputFocusGlow = Color(0x6622D3EE);     // Stronger cyan glow
  static const Color inputFill = Color(0xFF1E293B);          // Slightly lighter fill
  
  // ============ OTHER ============
  static const Color error = Color(0xFFFF6B6B);              // Soft coral red
  static const Color success = Color(0xFF2DD4BF);            // Teal green
  static const Color link = Color(0xFF26C6DA);               // Cyan links
  static const Color glow = Color(0xFF26C6DA);               // Glow effect
  
  // ============ GRADIENT DEFINITIONS ============
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientPurple, primary, gradientEnd], // Purple -> Cyan -> Green (Trio)
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A1A2E),
      Color(0xFF16213E),
      Color(0xFF0F0F23),
    ],
  );
  
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [gradientPurple, primary],
  );
  
  static const LinearGradient glowGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x4026C6DA), Color(0x00000000)],
  );
}

/// Animation durations and curves
class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 800);
  static const Duration verySlow = Duration(milliseconds: 1500);
  
  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve bouncyCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.easeInOutCubic;
}

/// AppTextStyles - Premium typography with Google Fonts
class AppTextStyles {
  // Logo/Brand text
  static TextStyle get logo => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );
  
  // Main heading "Join SoApp" - BOLD & VIBRANT
  static TextStyle get heading => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    shadows: [
      Shadow(
        color: AppColors.primary.withOpacity(0.5),
        blurRadius: 20,
      ),
    ],
  );
  
  // Subheading - Clear & Readable
  static TextStyle get subheading => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.5,
  );
  
  // Form field labels - BRIGHT & CLEAR
  static TextStyle get label => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.3,
  );
  
  // Hint text inside fields - VISIBLE
  static TextStyle get hint => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );
  
  // Body text
  static TextStyle get body => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  
  // Button text
  static TextStyle get button => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );
  
  // Link text
  static TextStyle get link => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  
  // Footer text
  static TextStyle get footer => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );
  
  // Small accent text
  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    letterSpacing: 1.2,
  );
}

/// AppTheme - Complete premium theme with vibrant aesthetics
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // Color scheme
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
      
      // Scaffold background
      scaffoldBackgroundColor: AppColors.background,
      
      // Text theme with Google Fonts
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ).copyWith(
        headlineLarge: AppTextStyles.heading,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body,
        labelMedium: AppTextStyles.label,
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        // Default border
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.inputBorder, width: 1),
        ),
        // Enabled border
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.inputBorder, width: 1),
        ),
        // Focused border
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.inputFocusBorder, width: 2),
        ),
        // Error border
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.error, width: 1),
        ),
        // Hint style
        hintStyle: AppTextStyles.hint,
        labelStyle: AppTextStyles.label,
      ),
      
      // Elevated button (gradient button)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: AppTextStyles.button,
          elevation: 0,
        ),
      ),
      
      // Text button (links)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.link,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      
      // Date picker theme
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: Colors.white,
        dayForegroundColor: WidgetStatePropertyAll(AppColors.textPrimary),
        todayForegroundColor: WidgetStatePropertyAll(AppColors.primary),
        todayBackgroundColor: WidgetStatePropertyAll(Colors.transparent),
        todayBorder: BorderSide(color: AppColors.primary),
      ),
    );
  }
}

/// Glassmorphism decoration helper
class GlassDecoration {
  static BoxDecoration get card => BoxDecoration(
    color: AppColors.glassBackground,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(
      color: AppColors.glassBorder,
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.2),
        blurRadius: 40,
        offset: const Offset(0, 10),
      ),
    ],
  );
  
  static BoxDecoration get input => BoxDecoration(
    color: AppColors.surfaceLight.withOpacity(0.5),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
      color: AppColors.inputBorder,
      width: 1,
    ),
  );
  
  static BoxDecoration inputFocused({Color? glowColor}) => BoxDecoration(
    color: AppColors.surfaceLight.withOpacity(0.5),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
      color: glowColor ?? AppColors.primary,
      width: 2,
    ),
    boxShadow: [
      BoxShadow(
        color: (glowColor ?? AppColors.primary).withOpacity(0.3),
        blurRadius: 12,
        spreadRadius: 0,
      ),
    ],
  );
}

