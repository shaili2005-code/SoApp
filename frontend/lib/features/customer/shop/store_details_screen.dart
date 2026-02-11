import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../../utils/theme.dart';
import '../shared/product_card_compact.dart';
import '../cart/cart_screen.dart';

class StoreDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> store;

  const StoreDetailsScreen({super.key, required this.store});

  @override
  State<StoreDetailsScreen> createState() => _StoreDetailsScreenState();
}

class _StoreDetailsScreenState extends State<StoreDetailsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _products = [];
  String _searchQuery = '';
  String? _selectedCategory;
  List<String> _categories = [];
  
  // Cart state for immediate feedback
  final Map<String, int> _cartQuantities = {};
  double _cartTotal = 0.0;
  int _cartItemCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStoreProducts();
    _loadCategories();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final result = await ApiService.getCart();
    if (result['success'] && mounted) {
      final cart = result['cart'];
      setState(() {
         _cartItemCount = cart['item_count'] ?? 0;
         _cartTotal = (cart['total'] ?? 0.0).toDouble();
         // If we had product-level quantities in cart API, we'd populate _cartQuantities here
         // For now, we start with 0 in UI or would need a more complex sync
      });
    }
  }

  Future<void> _loadCategories() async {
    final result = await ApiService.getStoreCategories(widget.store['id']);
    if (result['success'] && mounted) {
      setState(() {
        _categories = List<String>.from(result['categories'] ?? []);
      });
    }
  }

  Future<void> _loadStoreProducts() async {
    setState(() => _isLoading = true);
    
    // Fetch products filtered by this store
    final result = await ApiService.getProducts(
      storeId: widget.store['id'],
      search: _searchQuery.isEmpty ? null : _searchQuery,
      category: _selectedCategory,
    );

    if (result['success'] && mounted) {
      setState(() {
        _products = List<Map<String, dynamic>>.from(result['products']);
        _isLoading = false;
      });
    } else {
       if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateCart(Map<String, dynamic> product, int change) async {
    HapticFeedback.lightImpact();
    
    final currentQty = _cartQuantities[product['id']] ?? 0;
    final newQty = currentQty + change;
    
    if (newQty < 0) return;

    // Optimistic UI update
    setState(() {
      _cartQuantities[product['id']] = newQty;
      // Approximate total update (actual total comes from API)
      if (change > 0) {
         _cartItemCount++; 
         _cartTotal += (product['price'] as num).toDouble();
      } else {
         _cartItemCount--;
         _cartTotal -= (product['price'] as num).toDouble();
      }
    });

    final result = await ApiService.addToCart(
      productId: product['id'],
      quantity: change,
    );

    if (!result['success']) {
      // Revert if failed
      setState(() {
        _cartQuantities[product['id']] = currentQty;
         if (change > 0) {
           _cartItemCount--;
           _cartTotal -= (product['price'] as num).toDouble();
         } else {
           _cartItemCount++;
           _cartTotal += (product['price'] as num).toDouble();
         }
      });
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to update cart'), backgroundColor: Colors.red),
        );
      }
    } else {
      // Refresh actual cart to be sure
      _loadCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              _buildStickyHeader(),
              _buildProductsList(),
              // Extra padding for bottom cart bar
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
          if (_cartItemCount > 0)
            _buildBottomCartBar(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
       leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
        ),
        onPressed: () => Navigator.pop(context, true), // Return true to refresh home
      ),
      actions: [
         IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
            child: const Icon(Icons.search, color: Colors.black, size: 20),
          ),
          onPressed: () {
            // Focus search
          },
        ),
         IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
            child: const Icon(Icons.share, color: Colors.black, size: 20),
          ),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Store Image
            widget.store['image_url'] != null
                ? Image.network(
                    widget.store['image_url'],
                    fit: BoxFit.cover,
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.gradientPurple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Icon(Icons.store, size: 60, color: Colors.white54),
                    ),
                  ),
            
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),

            // Store Info on Image
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.store['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        widget.store['address'] ?? 'No address',
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                      const SizedBox(width: 12),
                       Icon(Icons.star, color: AppColors.warning, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.store['rating'] ?? 4.5}',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                       const SizedBox(width: 12),
                      const Icon(Icons.timer, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      const Text(
                        '25 mins',
                        style: TextStyle(color: Colors.white, fontSize: 13),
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
  
  Widget _buildStickyHeader() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickyHeaderDelegate(
        minHeight: 110, // Increased height for search + categories
        maxHeight: 110,
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
               // Search Bar
               Padding(
                 padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                 child: Container(
                   height: 40,
                   decoration: BoxDecoration(
                     color: AppColors.surface,
                     borderRadius: BorderRadius.circular(12),
                   ),
                   child: TextField(
                     decoration: InputDecoration(
                       hintText: 'Search in store...',
                       hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                       prefixIcon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                       border: InputBorder.none,
                       contentPadding: const EdgeInsets.symmetric(vertical: 10),
                     ),
                     style: TextStyle(color: AppColors.textPrimary),
                     onChanged: (value) {
                       setState(() {
                         _searchQuery = value;
                       });
                       // Debounce could be added here
                       _loadStoreProducts();
                     },
                   ),
                 ),
               ),
               
               // Categories
               if (_categories.isNotEmpty)
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _categories.length + 1,
                      itemBuilder: (context, index) {
                        final isAll = index == 0;
                        final label = isAll ? 'All' : _categories[index - 1];
                        final isSelected = isAll ? _selectedCategory == null : _selectedCategory == label;
                        
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(label), 
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = isAll ? null : label;
                              });
                              _loadStoreProducts();
                            },
                             backgroundColor: Colors.white,
                             selectedColor: Colors.black,
                             labelStyle: TextStyle(
                               color: isSelected ? Colors.white : Colors.black,
                               fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                               fontSize: 12,
                             ),
                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                             visualDensity: VisualDensity.compact,
                             shape: RoundedRectangleBorder(
                               borderRadius: BorderRadius.circular(20),
                               side: BorderSide(color: isSelected ? Colors.black : Colors.grey.withValues(alpha: 0.3)),
                             ),
                             showCheckmark: false,
                          ),
                        );
                      },
                    ),
                  ),
               const Divider(height: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_products.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No products available', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final product = _products[index];
            return ProductCardCompact(
              product: product,
              quantity: _cartQuantities[product['id']] ?? 0,
              onAdd: () => _updateCart(product, 1),
              onIncrement: () => _updateCart(product, 1),
              onDecrement: () => _updateCart(product, -1),
            );
          },
          childCount: _products.length,
        ),
      ),
    );
  }

  Widget _buildBottomCartBar() {
     return Positioned(
       bottom: 20,
       left: 16,
       right: 16,
       child: GestureDetector(
         onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CartScreen(onCartUpdated: () => _loadCart())),
            ).then((_) => _loadCart());
         },
         child: Container(
           padding: const EdgeInsets.all(16),
           decoration: BoxDecoration(
             color: AppColors.primary,
             borderRadius: BorderRadius.circular(16),
             boxShadow: [
               BoxShadow(
                 color: AppColors.primary.withValues(alpha: 0.4),
                 blurRadius: 10,
                 offset: const Offset(0, 4),
               ),
             ],
           ),
           child: Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 mainAxisSize: MainAxisSize.min,
                 children: [
                   Text(
                     '$_cartItemCount ITEMS',
                     style: TextStyle(
                       color: Colors.white.withValues(alpha: 0.8),
                       fontSize: 10,
                       fontWeight: FontWeight.bold,
                       letterSpacing: 1,
                     ),
                   ),
                   const SizedBox(height: 2),
                   Text(
                     '₹${_cartTotal.toStringAsFixed(0)}',
                     style: const TextStyle(
                       color: Colors.white,
                       fontSize: 16,
                       fontWeight: FontWeight.bold,
                     ),
                   ),
                 ],
               ),
               Row(
                 children: const [
                   Text(
                     'View Cart',
                     style: TextStyle(
                       color: Colors.white,
                       fontWeight: FontWeight.bold,
                       fontSize: 14,
                     ),
                   ),
                   SizedBox(width: 8),
                   Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
                 ],
               ),
             ],
           ),
         ),
       ),
     );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double minHeight;
  final double maxHeight;

  _StickyHeaderDelegate({
    required this.child,
    required this.minHeight,
    required this.maxHeight,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
