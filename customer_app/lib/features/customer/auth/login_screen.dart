// ============================================================
// login_screen.dart - Login Screen
// ============================================================
// Login screen that connects to the backend API.
// Uses ApiService for authentication.
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/widgets/custom_textfield.dart';
import 'package:soapp/widgets/animated_background.dart';
import 'package:soapp/widgets/glassmorphic_card.dart';
import 'package:soapp/widgets/animated_button.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/services/auth_storage.dart';
import 'signup_screen.dart';
import 'package:soapp/features/customer/shop/shopping_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _rememberMe = false;

  late AnimationController _logoController;
  late Animation<double> _logoAnimation;
  late List<AnimationController> _fieldControllers;
  late List<Animation<double>> _fieldAnimations;

  @override
  void initState() {
    super.initState();

    // Logo animation
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _logoAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoController.forward();

    // Field stagger animations (8 fields)
    _fieldControllers = List.generate(8, (index) {
      return AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      );
    });
    _fieldAnimations = _fieldControllers.map((c) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: c, curve: Curves.easeOut),
      );
    }).toList();

    // Stagger field animations
    for (int i = 0; i < _fieldControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 100 + (i * 80)), () {
        if (mounted) _fieldControllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _logoController.dispose();
    for (final c in _fieldControllers) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!value.contains('@')) return 'Enter a valid email';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  void _handleLogin() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    // Show loading
    setState(() => _isLoading = true);
    
    // Call the API
    final result = await ApiService.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    
    // Hide loading
    setState(() => _isLoading = false);
    
    if (!mounted) return;
    
    if (result['success']) {
      // Fetch the user to get their role
      final userResult = await ApiService.getCurrentUser();
      String role = 'customer';
      if (userResult['success']) {
        final user = userResult['user'] as Map<String, dynamic>?;
        role = user?['role'] ?? 'customer';
      }
      
      // STRICT ROLE CHECK (Modified for Store App)
      if (role != 'customer' && role != 'store') {
          // Invalid role for mobile app (e.g. admin)
          await AuthStorage.clearSession();
          if (!mounted) return;
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.lock_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(child: Text("Access Denied. Admin access is available on the Web Dashboard only.")),
                ],
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
          return;
      }

      // ============ SUCCESS ============
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text('Welcome back${role == 'store' ? ', Owner' : ''}! 🎉'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      
      // Navigate based on Role
      if (role == 'store') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ShoppingHomeScreen()),   // Store role also goes to shopping for now
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ShoppingHomeScreen()),
        );
      }
    } else {
      // ============ ERROR ============
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(result['message'])),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _navigateToSignup() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const SignupScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  // ============================================================
  // BUILD ANIMATED FIELD
  // ============================================================
  
  Widget _buildAnimatedField(int index, Widget child) {
    return AnimatedBuilder(
      animation: _fieldAnimations[index],
      builder: (context, _) {
        return Opacity(
          opacity: _fieldAnimations[index].value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - _fieldAnimations[index].value)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    
                    // ============================================================
                    // ANIMATED LOGO
                    // ============================================================
                    _buildAnimatedField(
                      0,
                      AnimatedBuilder(
                        animation: _logoAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _logoAnimation.value,
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.15),
                                    blurRadius: 30,
                                    spreadRadius: 0,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(16),
                              child: Image.asset('assets/logo.png', fit: BoxFit.contain),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // ============================================================
                    // HEADING
                    // ============================================================
                    _buildAnimatedField(
                      1,
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Welcome ',
                                style: AppTextStyles.heading,
                              ),
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.gradientPurple,
                                  ],
                                ).createShader(bounds),
                                child: Text(
                                  'Back!',
                                  style: AppTextStyles.heading.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '🔐 Sign in to continue your journey',
                            style: AppTextStyles.subheading,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 36),
                    
                    // ============================================================
                    // GLASSMORPHIC LOGIN CARD
                    // ============================================================
                    GlassmorphicCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // ============ EMAIL ============
                            _buildAnimatedField(
                              2,
                              CustomTextField(
                                label: 'Email Address',
                                hint: 'Enter your email',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: _validateEmail,
                              ),
                            ),
                            
                            const SizedBox(height: 22),
                            
                            // ============ PASSWORD ============
                            _buildAnimatedField(
                              3,
                              CustomTextField(
                                label: 'Password',
                                hint: 'Enter your password',
                                controller: _passwordController,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                validator: _validatePassword,
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // ============ REMEMBER ME & FORGOT PASSWORD ============
                            _buildAnimatedField(
                              4,
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Remember me checkbox
                                  GestureDetector(
                                    onTap: () {
                                      setState(() => _rememberMe = !_rememberMe);
                                    },
                                    child: Row(
                                      children: [
                                        AnimatedContainer(
                                          duration: AppAnimations.fast,
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(
                                              color: _rememberMe 
                                                  ? AppColors.primary 
                                                  : AppColors.inputBorder,
                                              width: 2,
                                            ),
                                            color: _rememberMe 
                                                ? AppColors.primary 
                                                : Colors.transparent,
                                            boxShadow: _rememberMe ? [
                                              BoxShadow(
                                                color: AppColors.primary.withValues(alpha: 0.4),
                                                blurRadius: 8,
                                              ),
                                            ] : null,
                                          ),
                                          child: _rememberMe
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Remember me',
                                          style: AppTextStyles.body,
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Forgot password
                                  GestureDetector(
                                    onTap: () {
                                      debugPrint('Forgot password tapped');
                                    },
                                    child: Text(
                                      'Forgot Password?',
                                      style: AppTextStyles.link,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 28),
                            
                            // ============ LOGIN BUTTON ============
                            _buildAnimatedField(
                              5,
                              AnimatedButton(
                                text: 'Sign In',
                                onPressed: _handleLogin,
                                isLoading: _isLoading,
                                icon: Icons.login_rounded,
                              ),
                            ),
                            
                            const SizedBox(height: 28),
                            
                            // ============ OR DIVIDER ============
                            _buildAnimatedField(
                              6,
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            AppColors.inputBorder,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      'or continue with',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.inputBorder,
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // ============ SOCIAL LOGIN BUTTONS ============
                            _buildAnimatedField(
                              7,
                              Row(
                                children: [
                                  Expanded(
                                    child: _SocialLoginButton(
                                      icon: Icons.g_mobiledata_rounded,
                                      label: 'Google',
                                      onTap: () => debugPrint('Google login'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SocialLoginButton(
                                      icon: Icons.apple,
                                      label: 'Apple',
                                      onTap: () => debugPrint('Apple login'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 28),
                    
                    // ============ SIGN UP LINK ============
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: AppTextStyles.body,
                        ),
                        GestureDetector(
                          onTap: _navigateToSignup,
                          child: Text(
                            'Sign Up',
                            style: AppTextStyles.link.copyWith(
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // ============ FOOTER ============
                    Text(
                      '© 2025 SoApp. All rights reserved.',
                      style: AppTextStyles.footer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Social Login Button Widget
class _SocialLoginButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialLoginButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_SocialLoginButton> createState() => _SocialLoginButtonState();
}

class _SocialLoginButtonState extends State<_SocialLoginButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppAnimations.fast,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _isHovered 
                ? AppColors.surfaceLight.withValues(alpha: 0.8) 
                : AppColors.surfaceLight.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered ? AppColors.primary : AppColors.inputBorder,
              width: 1.5,
            ),
            boxShadow: _isHovered ? [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 12,
              ),
            ] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                color: _isHovered ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  style: AppTextStyles.body.copyWith(
                    color: _isHovered ? AppColors.textPrimary : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
