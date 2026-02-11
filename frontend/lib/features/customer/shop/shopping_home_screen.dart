// ============================================================
// shopping_home_screen.dart - Premium Retail Shopping Dashboard
// ============================================================
// Features:
// - Dynamic animated header with gradient
// - Pulsing scan-to-shop button with glow
// - Glassmorphic cart summary widget
// - Animated promotional banners
// - Premium bottom navigation
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../../utils/theme.dart';
import '../shared/store_card_compact.dart';
import 'package:soapp/features/customer/shop/scan_product_screen.dart';
import 'package:soapp/features/customer/cart/cart_screen.dart';
import 'package:soapp/features/customer/profile/order_history_screen.dart';
import 'package:soapp/features/customer/profile/edit_profile_screen.dart';
import 'package:soapp/features/customer/shop/store_details_screen.dart';

class ShoppingHomeScreen extends StatefulWidget {
  const ShoppingHomeScreen({super.key});

  @override
  State<ShoppingHomeScreen> createState() => _ShoppingHomeScreenState();
}

class _ShoppingHomeScreenState extends State<ShoppingHomeScreen>
    with TickerProviderStateMixin {
  // User data
  Map<String, dynamic>? _user;
  bool _isLoading = true;
  
  // Cart data
  int _cartItemCount = 0;
  double _cartTotal = 0.0;
  
  // Dynamic data from API
  List<Map<String, dynamic>> _featuredStores = [];
  List<Map<String, dynamic>> _allStores = [];
  List<String> _categories = [];
  int _totalOrders = 0;
  double _totalSpent = 0.0;

  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late AnimationController _shimmerController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _floatAnimation;
  
  // Navigation
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadData();
  }

  void _setupAnimations() {
    // Pulse animation for scan button
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Float animation for elements
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Shimmer animation
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
  }

  Future<void> _loadData() async {
    // Fetch all data in parallel
    final results = await Future.wait([
      ApiService.getCurrentUser(),
      ApiService.getCart(),
      ApiService.getFeaturedStores(),
      ApiService.getCategories(),
      ApiService.getCustomerDashboard(),
      ApiService.getStores(),
    ]);

    final userResult = results[0];
    final cartResult = results[1];
    final storesResult = results[2];
    final catResult = results[3];
    final statsResult = results[4];
    final allStoresResult = results[5];

    if (!mounted) return;
    setState(() {
      if (userResult['success']) {
        _user = userResult['user'];
      }
      if (cartResult['success']) {
        final cart = cartResult['cart'];
        _cartItemCount = cart['item_count'] ?? 0;
        _cartTotal = (cart['total'] ?? 0.0).toDouble();
      }
      if (storesResult['success']) {
        _featuredStores = List<Map<String, dynamic>>.from(storesResult['stores'] ?? []);
      }
      if (catResult['success']) {
        _categories = List<String>.from(catResult['categories'] ?? []);
      }
      if (statsResult['success']) {
        final data = statsResult['data'];
        _totalOrders = data['total_orders'] ?? 0;
        _totalSpent = (data['total_spent'] ?? 0.0).toDouble();
      }
      if (allStoresResult['success']) {
        _allStores = List<Map<String, dynamic>>.from(allStoresResult['stores'] ?? []);
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated gradient background
          _buildAnimatedBackground(),

          // Main content
          SafeArea(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _buildCurrentPage(),
          ),
        ],
      ),
      bottomNavigationBar: _buildPremiumBottomNav(),
    );
  }

  Widget _buildAnimatedBackground() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (context, child) {
          return CustomPaint(
            painter: _ShoppingBackgroundPainter(
              animationValue: _floatController.value,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_currentNavIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return ScanProductScreen(
          onProductScanned: (product) {
            _loadData(); // Refresh cart
          },
        );
      case 2:
        return CartScreen(
          onCartUpdated: () => _loadData(),
        );
      case 3:
        return const OrderHistoryScreen();
      case 4:
        return _buildProfilePage();
      default:
        return _buildHomePage();
    }
  }

  // ============================================================
  // HOME PAGE - Main dashboard
  // ============================================================
  Widget _buildHomePage() {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with greeting
            _buildAnimatedHeader(),

            const SizedBox(height: 28),

            // Giant Scan Button (Hero)
            _buildHeroScanButton(),

            const SizedBox(height: 28),

            // Cart Summary (if items in cart)
            if (_cartItemCount > 0) ...[
              _buildCartSummaryCard(),
              const SizedBox(height: 28),
            ],

            // Customer Stats Cards
            _buildCustomerStats(),

            const SizedBox(height: 28),

            // Featured Stores
            if (_featuredStores.isNotEmpty) ...[
              _buildFeaturedStores(),
              const SizedBox(height: 28),
            ],

            // Browse by Category
            if (_categories.isNotEmpty) ...[
              _buildBrowseCategories(),
              const SizedBox(height: 28),
            ],

            // Quick Actions Grid
            _buildQuickActionsGrid(),

            const SizedBox(height: 28),
            
            // All Stores
            if (_allStores.isNotEmpty) ...[
              _buildAllStoresHeader(),
              const SizedBox(height: 16),
              _buildAllStoresList(),
               const SizedBox(height: 28),
            ],

            // How It Works
            _buildHowItWorks(),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedHeader() {
    final name = _user?['full_name'] ??
        _user?['email']?.split('@')[0] ??
        'Shopper';
    final hour = DateTime.now().hour;
    String greeting =
        hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value * 0.3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting with shimmer
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [
                          AppColors.textSecondary,
                          AppColors.primary,
                          AppColors.textSecondary,
                        ],
                        stops: [
                          0.0,
                          _shimmerController.value,
                          1.0,
                        ],
                      ).createShader(bounds),
                      child: Text(
                        '$greeting 👋',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.storefront_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Ready to shop',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Animated cart badge
              _buildCartBadge(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartBadge() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentNavIndex = 2);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.glassBorder.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Icon(
              Icons.shopping_cart_rounded,
              color: AppColors.textPrimary,
              size: 24,
            ),
          ),
          if (_cartItemCount > 0)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  _cartItemCount > 9 ? '9+' : '$_cartItemCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroScanButton() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            setState(() => _currentNavIndex = 1);
          },
          child: Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                gradient: AppColors.buttonGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: AppColors.gradientPurple.withValues(alpha: 0.3),
                    blurRadius: 40,
                    offset: const Offset(-10, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Animated icon with glow
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.3),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'TAP TO SCAN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Scan product • Add to cart • Walk out',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartSummaryCard() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentNavIndex = 2);
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.success.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.success.withValues(alpha: 0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.shopping_bag_rounded,
                color: AppColors.success,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Cart',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$_cartItemCount items • ₹${_cartTotal.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shop by Category',
          style: TextStyle(
             fontWeight: FontWeight.bold,
             fontSize: 18,
             letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: 0.8,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final cat = _categories[index];
            return Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.3)),
                    ),
                    child: Center(
                      child: Icon(Icons.category, color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cat,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
  Widget _buildFeaturedStores() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Text(
            'Featured Stores',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: -0.5,
            ),
          ),
        ),
        SizedBox(
          // Height for vertical card in horizontal list
          height: 260, 
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: _featuredStores.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 200, // Fixed width for horizontal scrolling
                  child: StoreCardCompact(
                    store: _featuredStores[index],
                    onTap: () => _navigateToStore(_featuredStores[index]),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAllStoresHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
           const Text(
            'All Stores Nearby',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          // Optional filter button could go here
        ],
      ),
    );
  }

  Widget _buildAllStoresList() {
    if (_allStores.isEmpty) {
       return Padding(
           padding: const EdgeInsets.all(40),
           child: Column(
             children: [
               Icon(Icons.store_mall_directory_outlined, size: 60, color: Colors.grey[300]),
               const SizedBox(height: 16),
               const Text('No stores found nearby', style: TextStyle(color: Colors.grey)),
             ],
           ),
       );
    }
    
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75, // Adjust based on card height/width ratio
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _allStores.length,
      itemBuilder: (context, index) {
        return StoreCardCompact(
          store: _allStores[index],
          onTap: () => _navigateToStore(_allStores[index]),
        );
      },
    );
  }

  void _navigateToStore(Map<String, dynamic> store) async {
    final cartUpdated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StoreDetailsScreen(store: store)),
    );
    if (cartUpdated == true) _loadData();
  }

  Widget _buildProfilePage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.surfaceLight,
            child: Icon(Icons.person, size: 50, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Text(
            _user?['full_name'] ?? 'User',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _user?['email'] ?? '',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: ElevatedButton(
              onPressed: () {
                 if (_user != null) {
                   Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => EditProfileScreen(user: _user))
                   ).then((_) => _loadData());
                 }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Edit Profile'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
           Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: ElevatedButton(
              onPressed: () async {
                 await ApiService.logout();
                 if (mounted) {
                   Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                 }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                foregroundColor: AppColors.error,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                 elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout),
                  SizedBox(width: 8),
                  Text('Logout'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PREMIUM BOTTOM NAVIGATION
  // ============================================================
  Widget _buildPremiumBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.glassBorder.withValues(alpha: 0.2),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_rounded, 'Home'),
            _buildNavItem(1, Icons.qr_code_scanner_rounded, 'Scan'),
            _buildNavItem(2, Icons.shopping_cart_rounded, 'Cart',
                badge: _cartItemCount),
            _buildNavItem(3, Icons.receipt_long_rounded, 'Orders'),
            _buildNavItem(4, Icons.person_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, {int badge = 0}) {
    final isActive = _currentNavIndex == index;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentNavIndex = index);
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                  size: 24,
                ),
                if (badge > 0)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMiniStat('Orders', '$_totalOrders', Icons.receipt_long),
          Container(width: 1, height: 40, color: AppColors.glassBorder.withValues(alpha: 0.2)),
          _buildMiniStat('Spent', '₹${_totalSpent.toInt()}', Icons.account_balance_wallet),
          Container(width: 1, height: 40, color: AppColors.glassBorder.withValues(alpha: 0.2)),
          _buildMiniStat('Saved', '₹${(_totalSpent * 0.1).toInt()}', Icons.savings),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildQuickActionsGrid() {
    final actions = [
      {'icon': Icons.favorite, 'label': 'Favorites', 'color': Colors.red},
      {'icon': Icons.history, 'label': 'Reorder', 'color': Colors.blue},
      {'icon': Icons.support_agent, 'label': 'Support', 'color': Colors.green},
      {'icon': Icons.card_giftcard, 'label': 'Offers', 'color': Colors.orange},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (action['color'] as Color).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(action['icon'] as IconData, color: action['color'] as Color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              action['label'] as String,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHowItWorks() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How it Works', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          _buildStep(1, 'Scan QR Code on product'),
          _buildStep(2, 'Add to cart & pay in app'),
          _buildStep(3, 'Show exit code & leave'),
        ],
      ),
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(text, style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

// ============================================================
// ANIMATED BACKGROUND PAINTER
// ============================================================
class _ShoppingBackgroundPainter extends CustomPainter {
  final double animationValue;

  _ShoppingBackgroundPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // Dark gradient background
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0F0F23),
          Color(0xFF1A1A2E),
          Color(0xFF16213E),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      bgPaint,
    );

    // Animated floating orbs
    final orbPaint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.15),
          AppColors.primary.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.8 + (animationValue * 30),
            size.height * 0.2 + (animationValue * 20),
          ),
          radius: 150,
        ),
      );

    canvas.drawCircle(
      Offset(
        size.width * 0.8 + (animationValue * 30),
        size.height * 0.2 + (animationValue * 20),
      ),
      150,
      orbPaint1,
    );

    final orbPaint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.gradientPurple.withValues(alpha: 0.1),
          AppColors.gradientPurple.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.2 - (animationValue * 20),
            size.height * 0.7 - (animationValue * 15),
          ),
          radius: 120,
        ),
      );

    canvas.drawCircle(
      Offset(
        size.width * 0.2 - (animationValue * 20),
        size.height * 0.7 - (animationValue * 15),
      ),
      120,
      orbPaint2,
    );
  }

  @override
  bool shouldRepaint(covariant _ShoppingBackgroundPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
