// ============================================================
// main.dart - SoApp Premium Mobile Experience
// ============================================================
// High-level m-commerce app with:
// - Session persistence (stays logged in)
// - First-time onboarding tour
// - Premium luxury theme
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soapp/features/customer/auth/landing_page.dart';
import 'package:soapp/features/customer/shop/shopping_home_screen.dart';
import 'package:soapp/features/customer/auth/onboarding_screen.dart';
import 'package:soapp/features/admin/admin_shell.dart';
import 'package:soapp/features/store/store_shell.dart';
import 'package:soapp/features/store/screens/store_pending_screen.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';

// ============================================================
// MAIN FUNCTION - App starts here
// ============================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI for premium look
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  
  // Lock to portrait for mobile-first experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const SoApp());
}

// ============================================================
// SOAPP - Root widget with premium theme
// ============================================================
class SoApp extends StatelessWidget {
  const SoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoApp',
      
      // Premium dark theme
      theme: AppTheme.darkTheme,
      
      debugShowCheckedModeBanner: false,
      
      // Smart auth wrapper - routes based on user role
      home: const AuthWrapper(),
    );
  }
}

// ============================================================
// AUTH WRAPPER - Smart navigation based on user state
// ============================================================
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  bool _hasCompletedOnboarding = false;
  
  String _userRole = 'customer';
  String _storeStatus = 'pending'; // For store owners: pending, approved, rejected
  
  // Animation
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _checkAppState();
  }

  void _setupAnimation() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<void> _checkAppState() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Check onboarding status
    _hasCompletedOnboarding = prefs.getBool('onboarding_completed') ?? false;
    
    // Check auth token
    final token = await AuthStorage.getToken();
    
    if (token != null) {
      // Verify token is still valid
      final result = await ApiService.getCurrentUser();
      
      if (result['success']) {
        final userData = result['user'] as Map<String, dynamic>?;
        setState(() {
          _isLoggedIn = true;
          _userRole = userData?['role'] ?? 'customer';
          _storeStatus = userData?['store_status'] ?? 'pending';
          _isLoading = false;
        });
        return;
      }
    }
    
    // No valid token
    setState(() {
      _isLoggedIn = false;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Premium loading screen
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated logo with gold glow
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.4),
                            blurRadius: 40,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              'S',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // Premium text
              Text(
                'SoApp',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 28,
                  letterSpacing: 2,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Premium Shopping Experience',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.gold,
                  letterSpacing: 1,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Gold loading indicator
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: AppColors.gold,
                  strokeWidth: 3,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Navigation logic
    // On web/desktop: Always show landing page first
    // Users can navigate to login/signup or see app features
    if (kIsWeb) {
      // Web: Always show landing page as entry point
      return const LandingPage();
    }
    
    // Mobile: Use the smart auth flow
    if (_isLoggedIn) {
      // Logged in - go to appropriate shell based on role
      switch (_userRole) {
        case 'admin':
          return const AdminShell();
        case 'store':
          // Check store approval status
          if (_storeStatus == 'approved') {
            return const StoreShell();
          } else {
            return const StorePendingScreen();
          }
        default:
          return const ShoppingHomeScreen();
      }
    } else if (!_hasCompletedOnboarding) {
      // First time user - show onboarding
      return const OnboardingScreen();
    } else {
      // Returning user - show landing/login
      return const LandingPage();
    }
  }
}
