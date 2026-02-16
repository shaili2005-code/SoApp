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
import 'package:soapp/features/customer/auth/login_screen.dart';
import 'package:soapp/features/customer/shop/shopping_home_screen.dart';
import 'package:soapp/features/customer/auth/onboarding_screen.dart';
import 'package:soapp/features/store/dashboard/store_dashboard_screen.dart';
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
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  
  // Lock to portrait for mobile-first experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const SoApp());
}

// ============================================================
// ROOT WIDGET
// ============================================================
class SoApp extends StatelessWidget {
  const SoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoApp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
    );
  }
}

// ============================================================
// AUTH WRAPPER - Decides which screen to show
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

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _checkAppState();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _checkAppState() async {
    await Future.delayed(const Duration(seconds: 2));
    
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding = prefs.getBool('onboarding_completed') ?? false;
    
    final token = await AuthStorage.getToken();
    
    if (token != null) {
      final result = await ApiService.getCurrentUser();
      
      if (result['success']) {
        final userData = result['user'] as Map<String, dynamic>?;
        final role = userData?['role'] ?? 'customer';
        
        // Allow both customer and store roles
        if (role == 'customer' || role == 'store') {
           setState(() {
            _isLoggedIn = true;
            _userRole = role;
            _isLoading = false;
          });
          return;
        } else {
           await AuthStorage.clearSession();
           debugPrint("Access Denied: Role $role is not allowed in Mobile App");
        }
      }
    }
    
    if (mounted) {
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _pulseAnimation, 
                    child: Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Hero(
                        tag: 'app_logo',
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                blurRadius: 30,
                                spreadRadius: 0,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Image.asset(
                            'assets/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
              Text(
                'SoApp',
                style: AppTextStyles.display.copyWith(
                  fontSize: 32,
                  color: AppColors.primary,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (kIsWeb) return const LandingPage();
    
    if (_isLoggedIn) {
       if (_userRole == 'store') {
         return const StoreDashboardScreen();
       }
       return const ShoppingHomeScreen();
    } else if (!_hasCompletedOnboarding) {
      return const OnboardingScreen();
    } else {
      return const LoginScreen();
    }
  }
}
