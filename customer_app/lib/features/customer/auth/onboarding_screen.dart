// ============================================================
// onboarding_screen.dart - First Time User Experience (Light Theme)
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/features/customer/auth/landing_page.dart';
import 'package:soapp/features/customer/auth/login_screen.dart'; // Direct to Login

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Skip the Queue',
      'desc': 'No more waiting in long lines. Just scan, pay, and walk out.',
      'icon': Icons.access_time_filled_rounded,
    },
    {
      'title': 'Smart Scanning',
      'desc': 'Use your phone to scan NFC tags on any product instantly.',
      'icon': Icons.qr_code_scanner_rounded,
    },
    {
      'title': 'Secure Payments',
      'desc': 'Experience seamless and secure checkout directly from the app.',
      'icon': Icons.verified_user_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Logo & Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo (Small)
                  Row(
                    children: [
                      Image.asset(
                        'assets/logo.png',
                        width: 32,
                        height: 32,
                        errorBuilder: (c, e, s) => Icon(Icons.shopping_bag, color: AppColors.primary),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'SoApp',
                        style: AppTextStyles.logo.copyWith(fontSize: 20, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  
                  // Skip Button
                  TextButton(
                    onPressed: _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),

            // Page Content (Expanded)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) => _buildPage(_pages[index]),
              ),
            ),

            // Bottom Controls
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 32 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? AppColors.primary
                              : AppColors.border, // Light grey for inactive
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Primary Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: AppAnimations.medium,
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _completeOnboarding();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                        shadowColor: AppColors.primary.withOpacity(0.3),
                      ),
                      child: Text(
                        _currentPage < _pages.length - 1 ? 'Next' : 'Get Started',
                        style: AppTextStyles.button,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration / Icon Circle
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05), // Very subtle background
              shape: BoxShape.circle,
            ),
            child: Icon(
              data['icon'],
              size: 100,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 48),
          
          // Title
          Text(
            data['title'],
            textAlign: TextAlign.center,
            style: AppTextStyles.display.copyWith(
              fontSize: 28, 
              color: AppColors.textPrimary // Dark text
            ),
          ),
          const SizedBox(height: 16),
          
          // Description
          Text(
            data['desc'],
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              height: 1.5,
              color: AppColors.textSecondary, // medium grey
            ),
          ),
        ],
      ),
    );
  }

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    
    if (mounted) {
      // Navigate directly to Login, skipping the old landing page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }
}
