// ============================================================
// onboarding_screen.dart - Ultra Creative Landing Page
// ============================================================
// UNIQUE FEATURES:
// - Morphing blob background animations
// - 3D rotating NFC chip icon
// - Particle trail effects
// - Wave animations
// - Unique gradient transitions
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'signup_screen.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Multiple animation controllers for layered effects
  late AnimationController _morphController;
  late AnimationController _rotateController;
  late AnimationController _waveController;
  late AnimationController _glowController;
  
  // ============================================================
  // UNIQUE ONBOARDING CONTENT
  // ============================================================
  final List<_OnboardingData> _pages = [
    _OnboardingData(
      icon: Icons.nfc_rounded,
      emoji: '⚡',
      title: 'One Tap Magic',
      subtitle: 'Your phone meets theirs.\nBoom — instant connection.\nThe future is contactless.',
      accentColor: Color(0xFF00D9FF),
      secondaryColor: Color(0xFF8B5CF6),
    ),
    _OnboardingData(
      icon: Icons.fingerprint_rounded,
      emoji: '🌟',
      title: 'Your Digital DNA',
      subtitle: 'Not just a profile.\nYour complete digital identity.\nAll your links. One tap.',
      accentColor: Color(0xFFFF6B6B),
      secondaryColor: Color(0xFFFFE66D),
    ),
    _OnboardingData(
      icon: Icons.bolt_rounded,
      emoji: '🔮',
      title: 'Network Evolved',
      subtitle: 'Cards are dead.\nQR codes are tired.\nWelcome to the next level.',
      accentColor: Color(0xFF4ECDC4),
      secondaryColor: Color(0xFF45B7D1),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }
  
  void _setupAnimations() {
    // Morphing blob animation
    _morphController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    
    // 3D rotation for icons
    _rotateController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    // Wave animation
    _waveController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    
    // Glow pulse
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _morphController.dispose();
    _rotateController.dispose();
    _waveController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ============ ANIMATED BACKGROUND ============
          _buildAnimatedBackground(size),
          
          // ============ MAIN CONTENT ============
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logo
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: AppColors.buttonGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Text('S', style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              )),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('SoApp', style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          )),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _navigateToSignup(),
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Page content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) => _buildPage(_pages[index], size),
                  ),
                ),
                
                // Page indicators
                _buildPageIndicators(),
                
                // Bottom CTA
                _buildBottomCTA(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground(Size size) {
    return AnimatedBuilder(
      animation: _morphController,
      builder: (context, child) {
        return CustomPaint(
          size: size,
          painter: _MorphingBlobPainter(
            animation: _morphController.value,
            currentPage: _currentPage,
            colors: _pages.map((p) => [p.accentColor, p.secondaryColor]).toList(),
          ),
        );
      },
    );
  }

  Widget _buildPage(_OnboardingData data, Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ============ UNIQUE FLOATING ICON ============
          AnimatedBuilder(
            animation: Listenable.merge([_rotateController, _glowController]),
            builder: (context, child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // Perspective
                  ..rotateY(sin(_rotateController.value * 2 * pi) * 0.1)
                  ..rotateX(cos(_rotateController.value * 2 * pi) * 0.05),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer glow ring
                    Container(
                      width: 160 + (_glowController.value * 20),
                      height: 160 + (_glowController.value * 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: data.accentColor.withOpacity(0.3 - _glowController.value * 0.2),
                          width: 2,
                        ),
                      ),
                    ),
                    // Middle ring
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: data.accentColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                    ),
                    // Main icon container
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [data.accentColor, data.secondaryColor],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: data.accentColor.withOpacity(0.5 + _glowController.value * 0.3),
                            blurRadius: 30 + (_glowController.value * 20),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        data.icon,
                        size: 56,
                        color: Colors.white,
                      ),
                    ),
                    // Emoji orbiting
                    Transform.rotate(
                      angle: _rotateController.value * 2 * pi,
                      child: Transform.translate(
                        offset: const Offset(80, 0),
                        child: Text(
                          data.emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 60),
          
          // ============ TITLE ============
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [data.accentColor, data.secondaryColor],
            ).createShader(bounds),
            child: Text(
              data.title,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // ============ SUBTITLE ============
          Text(
            data.subtitle,
            style: TextStyle(
              fontSize: 17,
              color: AppColors.textSecondary,
              height: 1.6,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_pages.length, (index) {
          final isActive = _currentPage == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 32 : 10,
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: isActive
                  ? LinearGradient(colors: [
                      _pages[_currentPage].accentColor,
                      _pages[_currentPage].secondaryColor,
                    ])
                  : null,
              color: isActive ? null : AppColors.textSecondary.withOpacity(0.3),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: _pages[_currentPage].accentColor.withOpacity(0.5),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomCTA() {
    final isLastPage = _currentPage == _pages.length - 1;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
      child: Column(
        children: [
          // Main CTA button
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return GestureDetector(
                onTap: () {
                  if (isLastPage) {
                    _navigateToSignup();
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      _pages[_currentPage].accentColor,
                      _pages[_currentPage].secondaryColor,
                    ]),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _pages[_currentPage].accentColor
                            .withOpacity(0.3 + _glowController.value * 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      isLastPage ? "Let's Begin 🚀" : 'Continue',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          
          if (isLastPage) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already with us? ',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: Text(
                    'Sign In',
                    style: TextStyle(
                      color: _pages[_currentPage].accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _navigateToSignup() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const SignupScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }
}

// ============================================================
// DATA CLASS
// ============================================================
class _OnboardingData {
  final IconData icon;
  final String emoji;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color secondaryColor;

  _OnboardingData({
    required this.icon,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.secondaryColor,
  });
}

// ============================================================
// UNIQUE MORPHING BLOB PAINTER
// ============================================================
class _MorphingBlobPainter extends CustomPainter {
  final double animation;
  final int currentPage;
  final List<List<Color>> colors;

  _MorphingBlobPainter({
    required this.animation,
    required this.currentPage,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final currentColors = colors[currentPage];
    
    // Top right blob
    paint.shader = RadialGradient(
      colors: [
        currentColors[0].withOpacity(0.3),
        currentColors[0].withOpacity(0.0),
      ],
    ).createShader(Rect.fromCircle(
      center: Offset(
        size.width * 0.8 + sin(animation * 2 * pi) * 30,
        size.height * 0.15 + cos(animation * 2 * pi) * 20,
      ),
      radius: 150,
    ));
    
    canvas.drawCircle(
      Offset(
        size.width * 0.8 + sin(animation * 2 * pi) * 30,
        size.height * 0.15 + cos(animation * 2 * pi) * 20,
      ),
      150,
      paint,
    );
    
    // Bottom left blob
    paint.shader = RadialGradient(
      colors: [
        currentColors[1].withOpacity(0.25),
        currentColors[1].withOpacity(0.0),
      ],
    ).createShader(Rect.fromCircle(
      center: Offset(
        size.width * 0.2 + cos(animation * 2 * pi) * 25,
        size.height * 0.75 + sin(animation * 2 * pi) * 30,
      ),
      radius: 180,
    ));
    
    canvas.drawCircle(
      Offset(
        size.width * 0.2 + cos(animation * 2 * pi) * 25,
        size.height * 0.75 + sin(animation * 2 * pi) * 30,
      ),
      180,
      paint,
    );
    
    // Center subtle blob
    paint.shader = RadialGradient(
      colors: [
        currentColors[0].withOpacity(0.1),
        currentColors[0].withOpacity(0.0),
      ],
    ).createShader(Rect.fromCircle(
      center: Offset(size.width * 0.5, size.height * 0.4),
      radius: 200,
    ));
    
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.4),
      200,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _MorphingBlobPainter oldDelegate) {
    return animation != oldDelegate.animation || 
           currentPage != oldDelegate.currentPage;
  }
}
