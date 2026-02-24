// ============================================================
// animated_background.dart — Dynamic Gradient Background
// ============================================================
// Two modes:
//   darkMode: true  → Deep blue auth gradient (for login/signup/onboarding)
//   darkMode: false → Subtle off-white gradient (for main app screens)
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final bool darkMode;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.darkMode = false,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _shapesController;
  late Animation<double> _gradientAnimation;

  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);

    _gradientAnimation = CurvedAnimation(
      parent: _gradientController,
      curve: Curves.easeInOut,
    );

    _shapesController = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _shapesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animated gradient background
        AnimatedBuilder(
          animation: _gradientAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: widget.darkMode
                    ? _buildDarkGradient()
                    : _buildLightGradient(),
              ),
            );
          },
        ),

        // Floating shapes
        ...List.generate(5, (index) => _FloatingShape(
          controller: _shapesController,
          index: index,
          darkMode: widget.darkMode,
        )),

        // Glow orbs
        _GlowOrb(
          controller: _gradientAnimation,
          alignment: const Alignment(-0.8, -0.6),
          color: widget.darkMode
              ? AppColors.accent.withValues(alpha: 0.12)
              : AppColors.primary.withValues(alpha: 0.05),
          size: 400,
        ),
        _GlowOrb(
          controller: _gradientAnimation,
          alignment: const Alignment(0.9, 0.7),
          color: widget.darkMode
              ? AppColors.primaryLight.withValues(alpha: 0.08)
              : AppColors.primary.withValues(alpha: 0.03),
          size: 350,
          reversed: true,
        ),

        // Content
        widget.child,
      ],
    );
  }

  // Deep blue → dark gradient for auth screens
  LinearGradient _buildDarkGradient() {
    final t = _gradientAnimation.value;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(
          const Color(0xFF1565C0),
          const Color(0xFF1976D2),
          t,
        )!,
        Color.lerp(
          const Color(0xFF0D47A1),
          const Color(0xFF0D47A1),
          t,
        )!,
        Color.lerp(
          const Color(0xFF0A1628),
          const Color(0xFF0D1B2A),
          t,
        )!,
      ],
      stops: const [0.0, 0.45, 1.0],
    );
  }

  // Subtle off-white for main app
  LinearGradient _buildLightGradient() {
    final t = _gradientAnimation.value;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(
          const Color(0xFFF8FAFC),
          const Color(0xFFF1F5F9),
          t,
        )!,
        Color.lerp(
          const Color(0xFFFFFFFF),
          const Color(0xFFF8FAFC),
          t,
        )!,
      ],
    );
  }
}

/// Floating shape — adapts to dark/light mode
class _FloatingShape extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final bool darkMode;

  const _FloatingShape({
    required this.controller,
    required this.index,
    required this.darkMode,
  });

  @override
  Widget build(BuildContext context) {
    final random = Random(index * 42);
    final size = 40.0 + random.nextDouble() * 80;
    final startX = random.nextDouble();
    final startY = random.nextDouble();

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final progress = (controller.value + index * 0.15) % 1.0;
        final x = startX + sin(progress * pi * 2) * 0.05;
        final y = startY + cos(progress * pi * 2) * 0.04;
        final opacity = darkMode
            ? 0.04 + sin(progress * pi) * 0.03
            : 0.02 + sin(progress * pi) * 0.015;

        return Positioned(
          left: MediaQuery.of(context).size.width * x - size / 2,
          top: MediaQuery.of(context).size.height * y - size / 2,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: index % 2 == 0 ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: index % 2 == 0
                  ? null
                  : BorderRadius.circular(size * 0.3),
              gradient: LinearGradient(
                colors: [
                  (darkMode ? AppColors.accent : AppColors.primary)
                      .withValues(alpha: opacity),
                  Colors.transparent,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: (darkMode ? Colors.white : AppColors.border)
                    .withValues(alpha: opacity * 1.5),
                width: 1,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Glowing orb that pulses gently
class _GlowOrb extends StatelessWidget {
  final Animation<double> controller;
  final Alignment alignment;
  final Color color;
  final double size;
  final bool reversed;

  const _GlowOrb({
    required this.controller,
    required this.alignment,
    required this.color,
    required this.size,
    this.reversed = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = reversed ? 1 - controller.value : controller.value;
        final scale = 0.95 + value * 0.1;

        return Positioned.fill(
          child: Align(
            alignment: alignment,
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color,
                      color.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
