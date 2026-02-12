// ============================================================
// animated_background.dart - Dynamic Gradient Background
// ============================================================
// Creates a stunning animated background with:
// - Smoothly transitioning gradient colors
// - Floating geometric shapes (circles, blobs)
// - Subtle glow effects
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';

/// AnimatedBackground - Full-screen animated gradient with floating shapes
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  
  const AnimatedBackground({
    super.key,
    required this.child,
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
    
    // Gradient color animation (slow, continuous)
    _gradientController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);
    
    _gradientAnimation = CurvedAnimation(
      parent: _gradientController,
      curve: Curves.easeInOut,
    );
    
    // Floating shapes animation
    _shapesController = AnimationController(
      duration: const Duration(seconds: 20),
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
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      const Color(0xFF1A1A2E),
                      const Color(0xFF2D1B4E),
                      _gradientAnimation.value,
                    )!,
                    Color.lerp(
                      const Color(0xFF16213E),
                      const Color(0xFF1A3A5C),
                      _gradientAnimation.value,
                    )!,
                    Color.lerp(
                      const Color(0xFF0F0F23),
                      const Color(0xFF0D1B2A),
                      _gradientAnimation.value,
                    )!,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
        ),
        
        // Floating shapes layer
        ...List.generate(6, (index) => _FloatingShape(
          controller: _shapesController,
          index: index,
        )),
        
        // Glow orbs
        _GlowOrb(
          controller: _gradientAnimation,
          alignment: const Alignment(-0.8, -0.6),
          color: AppColors.gradientPurple.withValues(alpha: 0.15),
          size: 300,
        ),
        _GlowOrb(
          controller: _gradientAnimation,
          alignment: const Alignment(0.9, 0.7),
          color: AppColors.primary.withValues(alpha: 0.12),
          size: 350,
          reversed: true,
        ),
        _GlowOrb(
          controller: _gradientAnimation,
          alignment: const Alignment(0.3, -0.3),
          color: AppColors.gradientPink.withValues(alpha: 0.08),
          size: 200,
        ),
        
        // Main content
        widget.child,
      ],
    );
  }
}

/// Floating geometric shape that moves slowly
class _FloatingShape extends StatelessWidget {
  final AnimationController controller;
  final int index;
  
  const _FloatingShape({
    required this.controller,
    required this.index,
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
        final x = startX + sin(progress * pi * 2) * 0.1;
        final y = startY + cos(progress * pi * 2) * 0.08;
        final opacity = 0.03 + sin(progress * pi) * 0.02;
        
        return Positioned(
          left: MediaQuery.of(context).size.width * x - size / 2,
          top: MediaQuery.of(context).size.height * y - size / 2,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: index % 2 == 0 ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: index % 2 == 0 ? null : BorderRadius.circular(size * 0.3),
              gradient: LinearGradient(
                colors: [
                  (index % 3 == 0 
                    ? AppColors.primary 
                    : index % 3 == 1 
                      ? AppColors.gradientPurple 
                      : AppColors.gradientPink
                  ).withValues(alpha: opacity),
                  Colors.transparent,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: AppColors.glassBorder.withValues(alpha: opacity * 2),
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
        final scale = 0.9 + value * 0.2;
        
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
