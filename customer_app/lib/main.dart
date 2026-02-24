// ============================================================
// main.dart — SoApp Premium Mobile Experience
// ============================================================
// Session persistence, onboarding, premium brand theme.
// Routes logged-in users to MainShell (persistent nav).
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soapp/features/customer/auth/login_screen.dart';
import 'package:soapp/features/customer/main_shell.dart';
import 'package:soapp/features/customer/auth/onboarding_screen.dart';
import 'package:soapp/features/store/dashboard/store_dashboard_screen.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';

// ============================================================
// MAIN FUNCTION
// ============================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // System bars match the deep blue brand
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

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
// AUTH WRAPPER — Splash → Onboarding → Login → MainShell
// ============================================================
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper>
    with SingleTickerProviderStateMixin {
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
    // ── Splash ──
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.authGradient,
          ),
          child: Center(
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
                              color: Colors.white.withValues(alpha: 0.12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.15),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withValues(alpha: 0.2),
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
                    color: Colors.white,
                    letterSpacing: -0.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Scan. Shop. Simplify.',
                  style: AppTextStyles.body.copyWith(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ── Logged in → MainShell (or store dashboard) ──
    if (_isLoggedIn) {
      if (_userRole == 'store') {
        return const StoreDashboardScreen();
      }
      return const MainShell();
    }

    // ── Not logged in ──
    if (!_hasCompletedOnboarding) {
      return const OnboardingScreen();
    }
    return const LoginScreen();
  }
}
