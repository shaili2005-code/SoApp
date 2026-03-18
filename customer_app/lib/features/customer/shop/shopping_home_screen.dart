import 'dart:async';
import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/utils/design_tokens.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/features/customer/product/product_details_screen.dart';
import 'package:soapp/features/customer/profile/profile_screen.dart';

class ShoppingHomeScreen extends StatefulWidget {
  const ShoppingHomeScreen({super.key});

  @override
  State<ShoppingHomeScreen> createState() => _ShoppingHomeScreenState();
}

class _ShoppingHomeScreenState extends State<ShoppingHomeScreen> {
  // Data State
  bool _isLoading = true;
  String? _currentStoreName;
  bool _isCheckedIn = false;

  // Dummy Categories
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Apparel', 'icon': Icons.checkroom_rounded, 'color': const Color(0xFFE8F5E9)},
    {'name': 'Electronics', 'icon': Icons.devices_rounded, 'color': const Color(0xFFE3F2FD)},
    {'name': 'Accessories', 'icon': Icons.watch_rounded, 'color': const Color(0xFFFFF3E0)},
    {'name': 'Footwear', 'icon': Icons.do_not_step_rounded, 'color': const Color(0xFFFCE4EC)},
    {'name': 'Beauty', 'icon': Icons.face_retouching_natural_rounded, 'color': const Color(0xFFF3E5F5)},
  ];

  // Products from API
  List<Map<String, dynamic>> _featuredProducts = [];

  // Stores from API (for store selector)
  List<dynamic> _availableStores = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      // Load featured products and stores in parallel
      final results = await Future.wait([
        ApiService.getProducts(limit: 8),
        ApiService.getStores(),
      ]);

      final productsResult = results[0];
      final storesResult = results[1];

      if (mounted) {
        setState(() {
          if (productsResult['success']) {
            _featuredProducts = List<Map<String, dynamic>>.from(
              (productsResult['products'] as List?)?.map((p) => Map<String, dynamic>.from(p)) ?? [],
            );
          }
          if (storesResult['success']) {
            _availableStores = storesResult['stores'] ?? [];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  void _showStoreSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
      builder: (context) => Container(
        padding: Spacing.cardPadding,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available Stores', style: AppTextStyles.heading),
            const SizedBox(height: Spacing.md),
            Expanded(
              child: _availableStores.isEmpty
                  ? Center(
                      child: Text('No stores available', style: AppTextStyles.body),
                    )
                  : ListView.separated(
                      itemCount: _availableStores.length,
                      separatorBuilder: (_, __) => const SizedBox(height: Spacing.sm),
                      itemBuilder: (context, index) {
                        final store = _availableStores[index];
                        final storeName = store['store_name'] ?? store['name'] ?? 'Store';
                        final storeAddress = store['address'] ?? store['city'] ?? '';
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: ComponentSize.avatarMedium,
                            height: ComponentSize.avatarMedium,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: Radii.buttonRadius,
                            ),
                            child: Icon(Icons.store_rounded, color: AppColors.textSecondary),
                          ),
                          title: Text(storeName, style: AppTextStyles.subheading),
                          subtitle: Text(storeAddress, style: AppTextStyles.caption),
                          trailing: ElevatedButton(
                            onPressed: () async {
                              setState(() {
                                _isCheckedIn = true;
                                _currentStoreName = storeName;
                                _isLoading = true;
                              });
                              Navigator.pop(context);
                              
                              try {
                                final productsResult = await ApiService.getProducts(limit: 50, storeId: store['id']);
                                if (mounted) {
                                  setState(() {
                                    if (productsResult['success']) {
                                      _featuredProducts = List<Map<String, dynamic>>.from(
                                        (productsResult['products'] as List?)?.map((p) => Map<String, dynamic>.from(p)) ?? [],
                                      );
                                    }
                                    _isLoading = false;
                                  });
                                }
                              } catch (e) {
                                if (mounted) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
                              minimumSize: Size.zero,
                            ),
                            child: const Text('Check In'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ============================================================
      // TOP APP BAR
      // ============================================================
      appBar: AppBar(
        titleSpacing: Spacing.md,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            // Brand Logo — subtle, 36px circle
            Container(
              width: ComponentSize.avatarSmall,
              height: ComponentSize.avatarSmall,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: Image.asset('assets/logo.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: Spacing.sm + Spacing.xs), // 12px

            // Location Selector
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shopping at',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _isCheckedIn ? _currentStoreName! : 'Select Location',
                          style: AppTextStyles.subheading.copyWith(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
            icon: CircleAvatar(
              backgroundColor: AppColors.surfaceAlt,
              child: Icon(Icons.person_outline_rounded, color: AppColors.textPrimary, size: ComponentSize.iconMedium),
            ),
          ),
          const SizedBox(width: Spacing.sm),
        ],
      ),

      // ============================================================
      // BODY CONTENT
      // ============================================================
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. CHECK-IN PROMPT
                  if (!_isCheckedIn) _buildCheckInCard(),

                  // 2. SEARCH BAR — full width with consistent padding
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
                    child: SizedBox(
                      height: ComponentSize.searchBarHeight,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search for t-shirts, watches, etc.',
                          prefixIcon: Icon(Icons.search_rounded, color: AppColors.textMuted),
                          fillColor: AppColors.surfaceAlt,
                          border: OutlineInputBorder(
                            borderRadius: Radii.inputRadius,
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. PROMO BANNER
                  _buildPromoBanner(),

                  // 4. CATEGORIES
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, Spacing.sm),
                    child: Text('Shop by Category', style: AppTextStyles.heading),
                  ),
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      padding: Spacing.pagePadding,
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: Spacing.md),
                      itemBuilder: (context, index) => _buildCategoryItem(_categories[index]),
                    ),
                  ),

                  // 5. FEATURED PRODUCTS
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, Spacing.sm),
                    child: Text('Featured Items', style: AppTextStyles.heading),
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: Spacing.pagePadding,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: ComponentSize.productCardAspectRatio,
                      crossAxisSpacing: Spacing.md,
                      mainAxisSpacing: Spacing.md,
                    ),
                    itemCount: _featuredProducts.length,
                    itemBuilder: (context, index) => _buildProductCard(_featuredProducts[index]),
                  ),
                ],
              ),
            ),
    );
  }

  // ============================================================
  // WIDGET HELPERS
  // ============================================================

  Widget _buildCheckInCard() {
    return Container(
      margin: Spacing.cardPadding,
      padding: Spacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.1),
        borderRadius: Radii.cardRadius,
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.storefront_rounded, color: AppColors.secondary, size: ComponentSize.iconMedium),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Start Shopping', style: AppTextStyles.subheading),
                Text('Check in to see products & prices', style: AppTextStyles.caption),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _showStoreSelector,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
              minimumSize: Size.zero,
            ),
            child: const Text('Check In'),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      margin: Spacing.pagePadding,
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.primary, // Solid — no gradient
        borderRadius: Radii.cardRadius,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.shopping_cart_outlined, color: Colors.white.withOpacity(0.15), size: 120),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.lg - Spacing.xs), // 20px
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.xs),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(Radii.badge),
                  ),
                  child: const Text('New Feature', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: Spacing.sm),
                const Text(
                  'Scan & Go\nExperience',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: Spacing.xs),
                const Text(
                  'Skip the queue entirely',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: category['color'],
            shape: BoxShape.circle,
          ),
          child: Icon(category['icon'], color: AppColors.textPrimary, size: ComponentSize.iconLarge),
        ),
        const SizedBox(height: Spacing.sm),
        Text(category['name'], style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final hasImage = product['image_url'] != null && product['image_url'].toString().isNotEmpty;
    final price = product['price'] is num ? '\$${product['price']}' : product['price'].toString();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: product)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: Radii.cardRadius,
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image / Placeholder
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.card)),
                  image: hasImage
                      ? DecorationImage(
                          image: NetworkImage(product['image_url']),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: !hasImage
                    ? Center(
                        child: Hero(
                          tag: 'product_img_${product['id'] ?? product['name']}',
                          child: Icon(Icons.image_not_supported_rounded, color: AppColors.textMuted, size: 40),
                        ),
                      )
                    : null,
              ),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(Spacing.sm + Spacing.xs), // 12px
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'],
                    style: AppTextStyles.subheading.copyWith(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text('${product['stock_quantity'] ?? 0} in stock', style: AppTextStyles.caption),
                  const SizedBox(height: Spacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(price, style: AppTextStyles.price),
                      // Mini Add Button
                      Container(
                        padding: const EdgeInsets.all(Spacing.xs),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(Icons.add, size: Spacing.md, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
