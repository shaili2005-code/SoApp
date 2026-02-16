// ============================================================
// glassmorphic_card.dart - Frosted Glass Container
// ============================================================
// Updated for Light Retail Theme
// - Uses high alpha white for "frosted" look on light bg
// - Subtle grey borders for definition
// ============================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';

/// GlassmorphicCard - Premium frosted glass container
class GlassmorphicCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsets padding;
  final double borderRadius;
  final double blur;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool showGlow;
  
  const GlassmorphicCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(28),
    this.borderRadius = 28,
    this.blur = 15, // Slightly reduced blur for cleaner look
    this.backgroundColor,
    this.borderColor,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showGlow ? [
          // Main soft shadow
          BoxShadow(
            color: Colors.black.withOpacity(0.08), // Light shadow for depth
            blurRadius: 30,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
          // Subtle rim shadow
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              // White with high alpha for legibility on light bg
              color: backgroundColor ?? Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor ?? Colors.white.withOpacity(0.5),
                width: 1.5,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.8),
                  Colors.white.withOpacity(0.5),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// GlassmorphicContainer - Simpler glass effect for inputs and smaller elements
class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final Color? backgroundColor;
  final bool hasFocus;
  final Color? focusColor;
  
  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.borderRadius = 14,
    this.backgroundColor,
    this.hasFocus = false,
    this.focusColor,
  });

  @override
  Widget build(BuildContext context) {
    final focus = focusColor ?? AppColors.primary;
    
    return AnimatedContainer(
      duration: AppAnimations.fast,
      curve: AppAnimations.defaultCurve,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withOpacity(0.9), // Almost solid white
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: hasFocus ? focus : AppColors.border,
          width: hasFocus ? 2 : 1,
        ),
        boxShadow: hasFocus ? [
          BoxShadow(
            color: focus.withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ] : [
          BoxShadow(
             color: Colors.black.withOpacity(0.03),
             blurRadius: 4,
             offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
