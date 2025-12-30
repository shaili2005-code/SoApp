// ============================================================
// theme.dart - SoApp PREMIUM Luxury Theme
// ============================================================
// Sleek, professional design inspired by:
// - Apple Pay / Tesla / Amex Black Card
// - Deep blacks, gold accents, clean whites
// - Glassmorphism with subtle gradients
// - Premium typography and animations
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// AppColors - Premium Luxury Palette
/// 
/// Color philosophy:
/// - Primary: Warm gold/amber for luxury feel
/// - Background: Deep blacks and charcoals
/// - Accents: Electric blue for tech modernity
/// - Text: Clean whites with proper hierarchy
class AppColors {
  // ============ PREMIUM ACCENT COLORS ============
  static const Color gold = Color(0xFFD4AF37);              // Luxury gold
  static const Color goldLight = Color(0xFFE8C547);         // Light gold
  static const Color goldDark = Color(0xFFB8962D);          // Dark gold
  static const Color electric = Color(0xFF00D4FF);          // Electric cyan
  static const Color electricPurple = Color(0xFF7C3AED);    // Vibrant purple
  static const Color emerald = Color(0xFF10B981);           // Premium green
  
  // ============ PRIMARY COLORS ============
  static const Color primary = Color(0xFFD4AF37);           // Gold primary
  static const Color primaryLight = Color(0xFFE8C547);      // Light gold
  static const Color primaryDark = Color(0xFFB8962D);       // Dark gold
  static const Color secondary = Color(0xFF7C3AED);         // Electric purple
  
  // Alternate: Electric theme (swap primary with electric)
  static const Color accentCyan = Color(0xFF00D4FF);        // Bright cyan
  static const Color accentPink = Color(0xFFEC4899);        // Hot pink
  
  // ============ BACKGROUND COLORS ============
  static const Color background = Color(0xFF0A0A0F);        // Almost black
  static const Color backgroundLight = Color(0xFF121218);   // Charcoal
  static const Color backgroundCard = Color(0xFF1A1A23);    // Card surface
  
  // ============ GLASSMORPHISM COLORS ============
  static const Color glassBackground = Color(0x14FFFFFF);   // 8% white
  static const Color glassBorder = Color(0x33FFFFFF);       // 20% white
  static const Color glassHighlight = Color(0x14FFFFFF);    // Subtle shine
  static const Color surface = Color(0xFF16161E);           // Dark surface
  static const Color surfaceLight = Color(0xFF1E1E28);      // Input background
  static const Color surfaceHover = Color(0xFF252530);      // Hover state
  
  // ============ TEXT COLORS ============
  static const Color textPrimary = Color(0xFFFFFFFF);       // Pure white
  static const Color textSecondary = Color(0xFFB8B8C0);     // Silver gray
  static const Color textMuted = Color(0xFF6B6B75);         // Muted gray
  static const Color textAccent = Color(0xFFD4AF37);        // Gold accent
  static const Color textGlow = Color(0xFFE8C547);          // Gold glow
  
  // ============ INPUT FIELD COLORS ============
  static const Color inputBorder = Color(0xFF2D2D3A);       // Subtle border
  static const Color inputFocusBorder = Color(0xFFD4AF37);  // Gold focus
  static const Color inputFocusGlow = Color(0x40D4AF37);    // Gold glow
  static const Color inputFill = Color(0xFF141419);         // Dark fill
  
  // ============ SEMANTIC COLORS ============
  static const Color error = Color(0xFFEF4444);             // Clean red
  static const Color success = Color(0xFF10B981);           // Emerald success
  static const Color warning = Color(0xFFF59E0B);           // Amber warning
  static const Color info = Color(0xFF3B82F6);              // Blue info
  static const Color link = Color(0xFFD4AF37);              // Gold links
  static const Color glow = Color(0xFFD4AF37);              // Gold glow
  
  // ============ GRADIENT DEFINITIONS ============
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, goldLight],
  );
  
  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4AF37),  // Gold
      Color(0xFFE8C547),  // Light gold
      Color(0xFFD4AF37),  // Gold
    ],
  );
  
  static const LinearGradient electricGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricPurple, electric],
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A0A0F),
      Color(0xFF0E0E15),
      Color(0xFF0A0A0F),
    ],
  );
  
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [gold, goldLight, gold],
    stops: [0.0, 0.5, 1.0],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A1A23),
      Color(0xFF16161E),
    ],
  );
  
  static const LinearGradient shimmerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0x00FFFFFF),
      Color(0x40FFFFFF),
      Color(0x00FFFFFF),
    ],
    stops: [0.0, 0.5, 1.0],
  );
  
  // ============ GRADIENT PRESETS ============
  static const gradientPurple = electricPurple;
  static const gradientStart = gold;
  static const gradientMiddle = goldLight;
  static const gradientEnd = gold;
  static const gradientPink = accentPink;
}

/// Animation durations and curves
class AppAnimations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration verySlow = Duration(milliseconds: 1000);
  
  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve bouncyCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.easeInOutCubic;
  static const Curve snappyCurve = Curves.easeOutExpo;
}

/// AppTextStyles - Premium typography
class AppTextStyles {
  // Logo/Brand text
  static TextStyle get logo => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );
  
  // Main heading - PREMIUM BOLD
  static TextStyle get heading => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -1,
    height: 1.2,
  );
  
  // Large display heading
  static TextStyle get display => GoogleFonts.poppins(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -2,
    height: 1.1,
  );
  
  // Subheading - Clean readable
  static TextStyle get subheading => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.6,
  );
  
  // Form field labels
  static TextStyle get label => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.2,
  );
  
  // Hint text
  static TextStyle get hint => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );
  
  // Input text
  static TextStyle get input => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
  
  // Body text
  static TextStyle get body => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );
  
  // Button text
  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Color(0xFF0A0A0F), // Dark on gold button
    letterSpacing: 0.5,
  );
  
  // Link text
  static TextStyle get link => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.gold,
  );
  
  // Caption/small text
  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
  
  // Footer text
  static TextStyle get footer => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );
  
  // Price/money text
  static TextStyle get price => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.gold,
    letterSpacing: -0.5,
  );
  
  // Badge/tag text
  static TextStyle get badge => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.5,
  );
}

/// AppTheme - Complete Flutter theme
class AppTheme {
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    
    // Scaffold
    scaffoldBackgroundColor: AppColors.background,
    
    // Color scheme
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      secondary: AppColors.electricPurple,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    
    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    
    // Cards
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.glassBorder, width: 1),
      ),
    ),
    
    // Elevated buttons (primary)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.background,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    
    // Text buttons
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.gold,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Input decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.inputBorder, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.inputBorder, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.gold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      labelStyle: AppTextStyles.label,
      hintStyle: AppTextStyles.hint,
    ),
    
    // Dialogs
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    
    // Bottom navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.gold,
      unselectedItemColor: AppColors.textMuted,
      type: BottomNavigationBarType.fixed,
    ),
    
    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surface,
      contentTextStyle: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    
    // Divider
    dividerTheme: DividerThemeData(
      color: AppColors.glassBorder,
      thickness: 1,
    ),
    
    // Progress indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.gold,
    ),
    
    // Splash & highlight
    splashColor: AppColors.gold.withValues(alpha: 0.1),
    highlightColor: AppColors.gold.withValues(alpha: 0.05),
    
    // Text theme
    textTheme: TextTheme(
      displayLarge: AppTextStyles.display,
      headlineLarge: AppTextStyles.heading,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      labelLarge: AppTextStyles.label,
    ),
  );
}
