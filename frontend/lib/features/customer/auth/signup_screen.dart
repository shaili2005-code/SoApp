// ============================================================
// signup_screen.dart - Sign Up Screen
// ============================================================
// Simple signup form with only the fields needed by backend:
// - Email* (required)
// - Password* (required)
// - Full Name (optional)
// - Phone (optional)
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/widgets/custom_textfield.dart';
import 'package:soapp/widgets/animated_background.dart';
import 'package:soapp/widgets/glassmorphic_card.dart';
import 'package:soapp/widgets/animated_button.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/services/api_service.dart';
import 'login_screen.dart';
import 'package:soapp/features/customer/shop/shopping_home_screen.dart';
import 'package:soapp/features/store/screens/store_pending_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  
  // ============================================================
  // FORM CONTROLLERS
  // ============================================================
  final _formKey = GlobalKey<FormState>();
  
  // Required fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Optional fields
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  
  // Store owner fields
  bool _isStoreOwner = false;
  final _storeNameController = TextEditingController();
  final _storeAddressController = TextEditingController();
  
  // Loading state
  bool _isLoading = false;
  
  // Animation controllers
  late AnimationController _entranceController;
  late AnimationController _logoController;
  late List<Animation<double>> _fieldAnimations;
  late Animation<double> _logoAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }
  
  // ============================================================
  // ANIMATIONS SETUP
  // ============================================================
  void _setupAnimations() {
    // Entrance animation for form fields (staggered effect)
    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Create staggered animations for each form element
    _fieldAnimations = List.generate(10, (index) {
      final start = (index * 0.08).clamp(0.0, 0.7);
      final end = (start + 0.3).clamp(0.0, 1.0);
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });
    
    // Logo pulse animation
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    _logoAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );
    
    // Start entrance animation
    Future.delayed(const Duration(milliseconds: 300), () {
      _entranceController.forward();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _storeNameController.dispose();
    _storeAddressController.dispose();
    _entranceController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  // ============================================================
  // VALIDATION METHODS
  // ============================================================
  
  /// Email validation
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Password validation
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Confirm password validation
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // ============================================================
  // FORM SUBMISSION - Calls real API
  // ============================================================
  void _handleCreateAccount() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    // Show loading
    setState(() => _isLoading = true);
    
    // Call the API
    final result = await ApiService.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _isStoreOwner ? 'store' : 'customer',
      storeName: _isStoreOwner ? _storeNameController.text.trim() : null,
      storeAddress: _isStoreOwner ? _storeAddressController.text.trim() : null,
    );
    
    // Hide loading
    setState(() => _isLoading = false);
    
    if (!mounted) return;
    
    if (result['success']) {
      // ============ SUCCESS ============
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text(result['message']),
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
      
      // Navigate based on role
      if (_isStoreOwner) {
        // Store owners go to pending approval screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const StorePendingScreen()),
        );
      } else {
        // Regular customers go to shopping home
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

  // ============================================================
  // ANIMATED FIELD BUILDER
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
                    const SizedBox(height: 20),
                    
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
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 30,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.asset(
                                  'assets/logo.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        gradient: AppColors.buttonGradient,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Center(
                                        child: Text('S', style: AppTextStyles.logo),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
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
                              Text('Join ', style: AppTextStyles.heading),
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [AppColors.primary, AppColors.gradientPurple],
                                ).createShader(bounds),
                                child: Text(
                                  'SoApp',
                                  style: AppTextStyles.heading.copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Scan. Shop. Simplify!',
                            style: AppTextStyles.subheading,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // ============================================================
                    // FORM CARD
                    // ============================================================
                    GlassmorphicCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // ============ EMAIL (Required) ============
                            _buildAnimatedField(
                              2,
                              CustomTextField(
                                label: 'Email *',
                                hint: 'Enter your email',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: _validateEmail,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ PASSWORD (Required) ============
                            _buildAnimatedField(
                              3,
                              CustomTextField(
                                label: 'Password *',
                                hint: 'Create a password (min 6 chars)',
                                controller: _passwordController,
                                isPassword: true,
                                validator: _validatePassword,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ CONFIRM PASSWORD ============
                            _buildAnimatedField(
                              4,
                              CustomTextField(
                                label: 'Confirm Password *',
                                hint: 'Confirm your password',
                                controller: _confirmPasswordController,
                                isPassword: true,
                                validator: _validateConfirmPassword,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ FULL NAME (Optional) ============
                            _buildAnimatedField(
                              5,
                              CustomTextField(
                                label: 'Full Name',
                                hint: 'Enter your name (optional)',
                                controller: _fullNameController,
                                keyboardType: TextInputType.name,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ PHONE (Optional) ============
                            _buildAnimatedField(
                              6,
                              CustomTextField(
                                label: 'Phone Number',
                                hint: 'Enter phone (optional)',
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                textInputAction: _isStoreOwner ? TextInputAction.next : TextInputAction.done,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ STORE OWNER TOGGLE ============
                            _buildAnimatedField(
                              7,
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: _isStoreOwner 
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : AppColors.surface.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isStoreOwner 
                                        ? AppColors.primary.withValues(alpha: 0.5)
                                        : AppColors.glassBorder,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: _isStoreOwner 
                                            ? AppColors.primary.withValues(alpha: 0.2)
                                            : AppColors.surface,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        Icons.storefront_rounded,
                                        color: _isStoreOwner ? AppColors.primary : AppColors.textSecondary,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "I'm a Store Owner",
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Register your retail business',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: _isStoreOwner,
                                      onChanged: (v) => setState(() => _isStoreOwner = v),
                                      activeColor: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            // ============ STORE FIELDS (Conditional) ============
                            if (_isStoreOwner) ...[
                              const SizedBox(height: 20),
                              _buildAnimatedField(
                                8,
                                CustomTextField(
                                  label: 'Store Name *',
                                  hint: 'Enter your store name',
                                  controller: _storeNameController,
                                  keyboardType: TextInputType.text,
                                  validator: (v) => _isStoreOwner && (v == null || v.isEmpty) 
                                      ? 'Store name is required' : null,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildAnimatedField(
                                9,
                                CustomTextField(
                                  label: 'Store Address *',
                                  hint: 'Enter store address',
                                  controller: _storeAddressController,
                                  keyboardType: TextInputType.streetAddress,
                                  textInputAction: TextInputAction.done,
                                  validator: (v) => _isStoreOwner && (v == null || v.isEmpty)
                                      ? 'Store address is required' : null,
                                ),
                              ),
                            ],
                            
                            const SizedBox(height: 32),
                            
                            // ============ CREATE ACCOUNT BUTTON ============
                            AnimatedButton(
                              text: 'Create Account',
                              onPressed: _handleCreateAccount,
                              isLoading: _isLoading,
                              icon: Icons.rocket_launch_outlined,
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // ============ SIGN IN LINK ============
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: AppTextStyles.body,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pushReplacement(
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return FadeTransition(
                                            opacity: animation,
                                            child: child,
                                          );
                                        },
                                        transitionDuration: const Duration(milliseconds: 300),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Sign In',
                                    style: AppTextStyles.link.copyWith(
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 28),
                    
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
