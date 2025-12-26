// ============================================================
// signup_screen.dart - Premium Dynamic Sign Up Experience
// ============================================================
// Complete redesign featuring:
// - Animated gradient background with floating shapes
// - Glassmorphic card container
// - Staggered entrance animations
// - Premium form fields with glow effects
// - Animated gradient button
// ============================================================

import 'package:flutter/material.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/animated_background.dart';
import '../widgets/glassmorphic_card.dart';
import '../widgets/animated_button.dart';
import '../utils/theme.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  // Text controllers for each field
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _dobController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Selected date of birth
  DateTime? _selectedDate;
  
  // Animation controllers
  late AnimationController _entranceController;
  late AnimationController _logoController;
  late List<Animation<double>> _fieldAnimations;
  late Animation<double> _logoAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }
  
  void _setupAnimations() {
    // Entrance animation for form fields (staggered)
    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Create staggered animations for each form element
    _fieldAnimations = List.generate(12, (index) {
      final start = (index * 0.06).clamp(0.0, 0.7);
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
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _dobController.dispose();
    _pincodeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _entranceController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  // ============================================================
  // VALIDATION METHODS
  // ============================================================
  
  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Please enter your $fieldName';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email address';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }
    if (value.length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please create a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validateDOB(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select your date of birth';
    }
    return null;
  }

  // ============================================================
  // DATE PICKER
  // ============================================================
  
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: AppTheme.darkTheme.copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  // ============================================================
  // FORM SUBMISSION
  // ============================================================
  
  void _handleCreateAccount() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      setState(() => _isLoading = false);
      
      // Print all values to console
      debugPrint('========================================');
      debugPrint('CREATE ACCOUNT - Form Submitted');
      debugPrint('========================================');
      debugPrint('Full Name: ${_fullNameController.text}');
      debugPrint('Phone: ${_phoneController.text}');
      debugPrint('Email: ${_emailController.text}');
      debugPrint('Username: ${_usernameController.text}');
      debugPrint('Date of Birth: ${_dobController.text}');
      debugPrint('Pincode: ${_pincodeController.text}');
      debugPrint('Password: ${_passwordController.text}');
      debugPrint('========================================');
      
      // Show success snackbar with animation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('Account created successfully! 🎉'),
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
      }
    }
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
                                    color: AppColors.primary.withOpacity(0.4),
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
                                        child: Text(
                                          'S',
                                          style: AppTextStyles.logo,
                                        ),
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
                    // HEADING WITH GLOWING GRADIENT
                    // ============================================================
                    _buildAnimatedField(
                      1,
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Join ',
                                style: AppTextStyles.heading,
                              ),
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [AppColors.primary, AppColors.gradientPurple],
                                ).createShader(bounds),
                                child: Text(
                                  'SoApp',
                                  style: AppTextStyles.heading.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                    
                    _buildAnimatedField(
                      2,
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Scan. Shop. Simplify your life!',
                          style: AppTextStyles.subheading,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // ============================================================
                    // GLASSMORPHIC FORM CARD
                    // ============================================================
                    GlassmorphicCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // ============ PROFILE IMAGE UPLOAD ============
                            _buildAnimatedField(
                              3,
                              Column(
                                children: [
                                  Text(
                                    'PROFILE PHOTO',
                                    style: AppTextStyles.caption,
                                  ),
                                  const SizedBox(height: 14),
                                  GestureDetector(
                                    onTap: () {
                                      debugPrint('Profile image upload tapped');
                                    },
                                    child: Container(
                                      width: 85,
                                      height: 85,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.primary.withOpacity(0.2),
                                            AppColors.gradientPurple.withOpacity(0.1),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: AppColors.primary.withOpacity(0.3),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary.withOpacity(0.2),
                                            blurRadius: 20,
                                            spreadRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.add_a_photo_outlined,
                                          color: AppColors.primary,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 28),
                            
                            // ============ FULL NAME ============
                            _buildAnimatedField(
                              4,
                              CustomTextField(
                                label: 'Full Name',
                                hint: 'Enter your full name',
                                controller: _fullNameController,
                                keyboardType: TextInputType.name,
                                validator: (v) => _validateRequired(v, 'full name'),
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ PHONE NUMBER ============
                            _buildAnimatedField(
                              5,
                              CustomTextField(
                                label: 'Phone Number',
                                hint: 'Enter your phone number',
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                validator: _validatePhone,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ EMAIL ADDRESS ============
                            _buildAnimatedField(
                              6,
                              CustomTextField(
                                label: 'Email Address',
                                hint: 'Enter your email address',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: _validateEmail,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ USERNAME ============
                            _buildAnimatedField(
                              7,
                              CustomTextField(
                                label: 'Username',
                                hint: 'Choose a unique username',
                                controller: _usernameController,
                                validator: (v) => _validateRequired(v, 'username'),
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ DATE OF BIRTH ============
                            _buildAnimatedField(
                              8,
                              CustomTextField(
                                label: 'Date of Birth',
                                hint: 'DD/MM/YYYY',
                                controller: _dobController,
                                isDatePicker: true,
                                onTap: _selectDate,
                                validator: _validateDOB,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ PINCODE ============
                            _buildAnimatedField(
                              9,
                              CustomTextField(
                                label: 'Pincode',
                                hint: 'Enter your pincode',
                                controller: _pincodeController,
                                keyboardType: TextInputType.number,
                                validator: (v) => _validateRequired(v, 'pincode'),
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ PASSWORD ============
                            _buildAnimatedField(
                              10,
                              CustomTextField(
                                label: 'Password',
                                hint: 'Create a strong password',
                                controller: _passwordController,
                                isPassword: true,
                                validator: _validatePassword,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ============ CONFIRM PASSWORD ============
                            _buildAnimatedField(
                              11,
                              CustomTextField(
                                label: 'Confirm Password',
                                hint: 'Confirm your password',
                                controller: _confirmPasswordController,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                validator: _validateConfirmPassword,
                              ),
                            ),
                            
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
                                            child: SlideTransition(
                                              position: Tween<Offset>(
                                                begin: const Offset(-0.1, 0),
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
                    
                    // ============================================================
                    // FOOTER
                    // ============================================================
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
