// ============================================================
// store_details_screen.dart — In-Store Product Browser
// ============================================================
// Matches reference image:
//   - Blue header with store name, back & profile icons
//   - Products / Categories / Offers TabBar
//   - In-Store Offers image banner
//   - Product cards: image, name, price, In Stock green badge
//   - "No image" placeholder for products without image
//   - Sticky "View Cart (N) >" orange bar at bottom
//   - 20s real-time polling for inventory updates
//   - Optimistic cart updates
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/features/customer/cart/cart_screen.dart';

// ── Brand colors ──────────────────────────────────────────────
class _C {
  static const primary = Color(0xFF1565C0);
  static const primaryLight = Color(0xFF1976D2);
  static const accent = Color(0xFFFF6D00);
  static const bg = Color(0xFFF4F6FA);
  static const card = Colors.white;
  static const textDark = Color(0xFF0D1B2A);
  static const textMid = Color(0xFF4A5568);
  static const textLight = Color(0xFF9AA5B4);
  static const green = Color(0xFF2E7D32);
  static const greenBg = Color(0xFFE8F5E9);
  static const redBg = Color(0xFFFFEBEE);
  static const red = Color(0xFFC62828);
}

class StoreDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> store;

  const StoreDetailsScreen({super.key, required this.store});

  @override
  State<StoreDetailsScreen> createState() => _StoreDetailsScreenState();
}

class _StoreDetailsScreenState extends State<StoreDetailsScreen>
    with TickerProviderStateMixin {
  // ── Tab controller ─────────────────────────────────────────
  late TabController _tabController;

  // ── Product state ──────────────────────────────────────────
  bool _isLoading = true;
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _searchQuery = '';

  // ── Cart state (optimistic) ────────────────────────────────
  final Map<String, int> _cartQty = {};   // productId → quantity
  int _cartCount = 0;
  double _cartTotal = 0.0;
  String? _storeId;

  // ── Real-time ─────────────────────────────────────────────
  Timer? _pollTimer;

  // ── Lifecycle ─────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _storeId = widget.store['id']?.toString();
    _loadData();
    _loadCart();
    // Real-time: refresh inventory every 20 seconds
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) => _loadProducts(silent: true));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pollTimer?.cancel();
    super.dispose();
  }

  // ── Data loading ───────────────────────────────────────────
  Future<void> _loadData() async {
    await Future.wait([_loadProducts(), _loadCategories()]);
  }

  Future<void> _loadProducts({bool silent = false}) async {
    if (!silent && mounted) setState(() => _isLoading = true);

    final result = await ApiService.getProducts(
      storeId: _storeId,
      search: _searchQuery.isEmpty ? null : _searchQuery,
      category: _selectedCategory == 'All' ? null : _selectedCategory,
    );

    if (mounted && result['success'] == true) {
      final products = List<Map<String, dynamic>>.from(
        (result['products'] as List? ?? []).map((p) => Map<String, dynamic>.from(p)),
      );
      setState(() {
        _products = products;
        _filteredProducts = products;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCategories() async {
    final result = await ApiService.getStoreCategories(_storeId ?? '');
    if (mounted && result['success'] == true) {
      final cats = List<String>.from(result['categories'] ?? []);
      setState(() => _categories = ['All', ...cats]);
    }
  }

  Future<void> _loadCart() async {
    final result = await ApiService.getCart();
    if (mounted && result['success'] == true) {
      final cart = result['cart'] as Map<String, dynamic>? ?? {};
      setState(() {
        _cartCount = (cart['item_count'] ?? 0) as int;
        _cartTotal = ((cart['total'] ?? 0) as num).toDouble();
      });
    }
  }

  // ── Cart updates (optimistic) ──────────────────────────────
  Future<void> _addToCart(Map<String, dynamic> product) async {
    HapticFeedback.lightImpact();
    final id = product['id'].toString();
    final price = (product['price'] as num).toDouble();
    final stock = (product['stock_quantity'] ?? 0) as int;

    if (stock <= 0) {
      _showSnack('Out of stock', isError: true);
      return;
    }

    // Optimistic UI
    setState(() {
      _cartQty[id] = (_cartQty[id] ?? 0) + 1;
      _cartCount++;
      _cartTotal += price;
    });

    final result = await ApiService.addToCart(productId: id, quantity: 1);
    if (!result['success'] && mounted) {
      setState(() {
        _cartQty[id] = (_cartQty[id] ?? 1) - 1;
        _cartCount--;
        _cartTotal -= price;
      });
      _showSnack(result['message'] ?? 'Failed to add to cart', isError: true);
    }
  }

  Future<void> _decrementCart(Map<String, dynamic> product) async {
    HapticFeedback.selectionClick();
    final id = product['id'].toString();
    final price = (product['price'] as num).toDouble();
    final qty = _cartQty[id] ?? 0;
    if (qty <= 0) return;

    setState(() {
      _cartQty[id] = qty - 1;
      _cartCount = (_cartCount - 1).clamp(0, 999);
      _cartTotal = (_cartTotal - price).clamp(0, 999999);
    });

    // Find cart item ID to update/remove
    await ApiService.addToCart(productId: id, quantity: -1);
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? _C.red : _C.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CartScreen(onCartUpdated: _loadCart)),
    ).then((_) => _loadCart());
  }

  // ── BUILD ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final storeName = widget.store['name']?.toString() ?? 'Store';

    return Scaffold(
      backgroundColor: _C.bg,
      body: Column(
        children: [
          // ── Blue gradient header ──
          _buildHeader(storeName),
          // ── Tab bar ──
          _buildTabBar(),
          // ── Content ──
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildProductsTab(),
                _buildCategoriesTab(),
                _buildOffersTab(),
              ],
            ),
          ),
        ],
      ),
      // ── Bottom cart bar ──
      bottomNavigationBar: _cartCount > 0 ? _buildCartBar() : null,
    );
  }

  // ── HEADER ────────────────────────────────────────────────
  Widget _buildHeader(String storeName) {
    final imageUrl = widget.store['image_url']?.toString();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_C.primary, _C.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  // Store logo thumbnail
                  if (imageUrl != null && imageUrl.isNotEmpty)
                    Container(
                      width: 36,
                      height: 36,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white30, width: 1),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(Icons.store_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      storeName,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.person_outline_rounded, color: Colors.white, size: 24),
                ],
              ),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  onChanged: (q) {
                    setState(() => _searchQuery = q);
                    _loadProducts();
                  },
                  style: GoogleFonts.inter(fontSize: 14, color: _C.textDark),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: GoogleFonts.inter(fontSize: 14, color: _C.textLight),
                    prefixIcon: const Icon(Icons.search_rounded, color: _C.primary, size: 20),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── TAB BAR ───────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: _C.primary,
        unselectedLabelColor: _C.textMid,
        labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
        indicatorColor: _C.primary,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Products'),
          Tab(text: 'Categories'),
          Tab(text: 'Offers'),
        ],
      ),
    );
  }

  // ── PRODUCTS TAB ──────────────────────────────────────────
  Widget _buildProductsTab() {
    if (_isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _shimmer(height: 100),
        ),
      );
    }

    if (_products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 64, color: _C.textLight),
            const SizedBox(height: 16),
            Text('No products available',
                style: GoogleFonts.inter(fontSize: 15, color: _C.textMid)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _products.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _buildProductCard(_products[i]),
      ),
    );
  }

  // ── PRODUCT CARD ──────────────────────────────────────────
  Widget _buildProductCard(Map<String, dynamic> product) {
    final id = product['id'].toString();
    final name = product['name']?.toString() ?? '';
    final price = (product['price'] as num).toDouble();
    final discountPrice = product['discount_price'] != null
        ? (product['discount_price'] as num).toDouble()
        : null;
    final stock = (product['stock_quantity'] ?? 0) as int;
    final imageUrl = product['image_url']?.toString();
    final qty = _cartQty[id] ?? 0;
    final inStock = stock > 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          // ── Product Image ──
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl != null && imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2, color: _C.primary),
                    ),
                    errorWidget: (_, __, ___) => _noImagePlaceholder(),
                  )
                : _noImagePlaceholder(),
          ),
          const SizedBox(width: 14),

          // ── Info ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: _C.textDark),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '₹${discountPrice != null ? discountPrice.toStringAsFixed(0) : price.toStringAsFixed(0)}',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _C.primary,
                      ),
                    ),
                    if (discountPrice != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '₹${price.toStringAsFixed(0)}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: _C.textLight,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                // Stock badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: inStock ? _C.greenBg : _C.redBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        size: 10,
                        color: inStock ? _C.green : _C.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        inStock ? 'In Stock' : 'Out of Stock',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: inStock ? _C.green : _C.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // ── Add / Qty controls ──
          if (!inStock)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('N/A',
                  style: GoogleFonts.inter(fontSize: 12, color: _C.textLight, fontWeight: FontWeight.w600)),
            )
          else if (qty == 0)
            GestureDetector(
              onTap: () => _addToCart(product),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _C.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: _C.primary, width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _decrementCart(product),
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      child: const Icon(Icons.remove_rounded, size: 16, color: _C.primary),
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '$qty',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: _C.primary),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _addToCart(product),
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      child: const Icon(Icons.add_rounded, size: 16, color: _C.primary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── CATEGORIES TAB ───────────────────────────────────────
  Widget _buildCategoriesTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: _categories.length,
      itemBuilder: (_, i) {
        final cat = _categories[i];
        final isSelected = _selectedCategory == cat;
        return GestureDetector(
          onTap: () {
            setState(() => _selectedCategory = cat);
            _loadProducts();
            _tabController.animateTo(0);
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? _C.primary : _C.card,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 6)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.category_rounded,
                  color: isSelected ? Colors.white : _C.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  cat,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : _C.textDark,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── OFFERS TAB ─────────────────────────────────────────────
  Widget _buildOffersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // In-Store Offers Banner
          Container(
            width: double.infinity,
            height: 140,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '🏷️ In-Store Offers',
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Buy 1 Get 1 Free',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'On selected items in store',
                        style: GoogleFonts.inter(fontSize: 13, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Active Deals',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: _C.textDark),
          ),
          const SizedBox(height: 12),
          _offerTile('🎁', 'Buy 1 Get 1', 'On all dairy products', 'TODAY ONLY'),
          _offerTile('💰', '10% Off', 'On orders above ₹500', 'ONGOING'),
          _offerTile('🚀', 'Flash Sale', 'Fresh produce \u2013 up to 30% off', 'LIMITED'),
        ],
      ),
    );
  }

  Widget _offerTile(String emoji, String title, String subtitle, String badge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: _C.textDark)),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: _C.textMid)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6D00).withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(badge, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: _C.accent)),
          ),
        ],
      ),
    );
  }

  // ── CART BAR ─────────────────────────────────────────────
  Widget _buildCartBar() {
    return SafeArea(
      child: GestureDetector(
        onTap: _openCart,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          height: 54,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: _C.accent.withAlpha(80), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$_cartCount',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'View Cart',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              Text(
                '₹${_cartTotal.toStringAsFixed(0)}',
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────
  Widget _noImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.image_not_supported_rounded, color: _C.textLight, size: 24),
        const SizedBox(height: 4),
        Text('No Image', style: GoogleFonts.inter(fontSize: 9, color: _C.textLight)),
      ],
    );
  }

  Widget _shimmer({required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
