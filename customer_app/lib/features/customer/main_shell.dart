// ============================================================
// main_shell.dart — Persistent Navigation Shell
// ============================================================
// IndexedStack with 4 tabs: Home, Orders, Cart, Profile
// Center-docked SCAN FAB with pulse animation
// Consistent bottom nav with micro-interactions
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/utils/design_tokens.dart';
import 'package:soapp/features/customer/shop/shopping_home_screen.dart';
import 'package:soapp/features/customer/orders/orders_screen.dart';
import 'package:soapp/features/customer/cart/cart_screen.dart';
import 'package:soapp/features/customer/profile/profile_screen.dart';
import 'package:soapp/features/customer/shop/scan_product_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  // Scan button pulse
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<Widget> _tabs = const [
    ShoppingHomeScreen(),
    OrdersScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: AppAnimations.scanPulse,
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  void _handleScanTap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScanProductScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true, // Allows body to extend behind the floating nav bar

      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),

      // ── ENHANCED GLOWING SCAN FAB ──
      floatingActionButton: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: child,
          );
        },
        child: Container(
          width: 72, // Larger FAB
          height: 72,
          margin: const EdgeInsets.only(top: 30), // Push it slightly up from nav
          decoration: BoxDecoration(
            gradient: AppColors.buttonGradient,
            shape: BoxShape.circle,
            boxShadow: AppColors.floatingShadow,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: FloatingActionButton(
            onPressed: _handleScanTap,
            backgroundColor: Colors.transparent,
            elevation: 0,
            hoverElevation: 0,
            focusElevation: 0,
            highlightElevation: 0,
            shape: const CircleBorder(),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.nfc_rounded, size: 32, color: Colors.white),
                SizedBox(height: 2),
                Text('SCAN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // ── FLOATING GLASS NAV BAR ──
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        decoration: AppColors.glassDecoration,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BottomAppBar(
            padding: EdgeInsets.zero,
            color: Colors.transparent,
            elevation: 0,
            height: 72,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', 0),
                _buildNavItem(Icons.receipt_long_rounded, 'Orders', 1),
                const SizedBox(width: 48), // Gap for FAB
                _buildNavItem(Icons.shopping_cart_rounded, 'Cart', 2),
                _buildNavItem(Icons.person_rounded, 'Profile', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 60,
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(
                  icon,
                  key: ValueKey<bool>(isSelected),
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                  size: isSelected ? 26 : 24,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isSelected ? 1.0 : 0.0,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.primary, // Neon indicator dot
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary,
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
