// ============================================================
// glassmorphic_card.dart - Frosted Glass Container
// ============================================================
// Beautiful glassmorphism effect with:
// - Backdrop blur (frosted glass)
// - Semi-transparent background
// - Subtle border glow
// - Soft shadows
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
    this.blur = 20,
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
          // Outer glow
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
          // Main shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 30,
            spreadRadius: -5,
            offset: const Offset(0, 15),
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
              color: backgroundColor ?? AppColors.glassBackground,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor ?? AppColors.glassBorder,
                width: 1.5,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.02),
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
        color: backgroundColor ?? AppColors.surfaceLight.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: hasFocus ? focus : AppColors.inputBorder,
          width: hasFocus ? 2 : 1,
        ),
        boxShadow: hasFocus ? [
          BoxShadow(
            color: focus.withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ] : null,
      ),
      child: child,
    );
  }
}
