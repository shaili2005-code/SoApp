// ============================================================
// cart_screen.dart - Premium Shopping Cart
// ============================================================
// Features:
// - Animated cart items with swipe-to-delete
// - Quantity adjustment with haptic feedback
// - Dynamic total calculation
// - Premium checkout button
// - Empty cart state with animation
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/features/customer/checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback? onCartUpdated;

  const CartScreen({super.key, this.onCartUpdated});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> with TickerProviderStateMixin {
  // Cart data
  List<Map<String, dynamic>> _cartItems = [];
  int _itemCount = 0;
  double _subtotal = 0.0;
  double _tax = 0.0;
  double _total = 0.0;
  bool _isLoading = true;

  // Animation
  late AnimationController _emptyCartController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadCart();
  }

  void _setupAnimations() {
    _emptyCartController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _emptyCartController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadCart() async {
    setState(() => _isLoading = true);

    final result = await ApiService.getCart();

    if (result['success'] && mounted) {
      final cart = result['cart'];
      setState(() {
        _cartItems = List<Map<String, dynamic>>.from(cart['items'] ?? []);
        _itemCount = cart['item_count'] ?? 0;
        _subtotal = (cart['subtotal'] ?? 0.0).toDouble();
        _tax = (cart['tax_amount'] ?? 0.0).toDouble();
        _total = (cart['total'] ?? 0.0).toDouble();
        _isLoading = false;
      });
    } else {
      // Mock data for demo
      setState(() {
        _cartItems = [
          {
            'id': '1',
            'product_id': 'prod_1',
            'quantity': 2,
            'unit_price': 4.99,
            'subtotal': 9.98,
            'product': {
              'id': 'prod_1',
              'name': 'Organic Fresh Milk',
              'price': 4.99,
              'category': 'Dairy',
            },
          },
          {
            'id': '2',
            'product_id': 'prod_3',
            'quantity': 1,
            'unit_price': 14.99,
            'subtotal': 14.99,
            'product': {
              'id': 'prod_3',
              'name': 'Premium Coffee Beans',
              'price': 14.99,
              'category': 'Beverages',
            },
          },
        ];
        _itemCount = 3;
        _subtotal = 24.97;
        _tax = 2.00;
        _total = 26.97;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateQuantity(int index, int newQuantity) async {
    if (newQuantity < 1) return;

    HapticFeedback.selectionClick();

    final item = _cartItems[index];
    setState(() {
      _cartItems[index]['quantity'] = newQuantity;
      _cartItems[index]['subtotal'] = newQuantity * item['unit_price'];
      _recalculateTotals();
    });

    await ApiService.updateCartItem(
      itemId: item['id'],
      quantity: newQuantity,
    );

    widget.onCartUpdated?.call();
  }

  Future<void> _removeItem(int index) async {
    HapticFeedback.mediumImpact();

    final item = _cartItems[index];
    setState(() {
      _cartItems.removeAt(index);
      _recalculateTotals();
    });

    await ApiService.removeFromCart(item['id']);
    widget.onCartUpdated?.call();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item['product']['name']} removed'),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: AppColors.primary,
            onPressed: () {
              // Restore item
              setState(() {
                _cartItems.insert(index, item);
                _recalculateTotals();
              });
            },
          ),
        ),
      );
    }
  }

  void _recalculateTotals() {
    _subtotal = _cartItems.fold(
      0.0,
      (sum, item) => sum + (item['subtotal'] as num).toDouble(),
    );
    _itemCount = _cartItems.fold(
      0,
      (sum, item) => sum + (item['quantity'] as int),
    );
    _tax = _subtotal * 0.08;
    _total = _subtotal + _tax;
  }

  @override
  void dispose() {
    _emptyCartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (_cartItems.isEmpty) {
      return _buildEmptyCart();
    }

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Cart',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$_itemCount items',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () async {
                  HapticFeedback.mediumImpact();
                  await ApiService.clearCart();
                  setState(() => _cartItems.clear());
                  _recalculateTotals();
                  widget.onCartUpdated?.call();
                },
                child: Text(
                  'Clear All',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Cart items list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _cartItems.length,
            itemBuilder: (context, index) {
              return _buildCartItem(_cartItems[index], index);
            },
          ),
        ),

        // Bottom checkout section
        _buildCheckoutSection(),
      ],
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _bounceAnimation.value),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Your cart is empty',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start scanning products to add them here',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    final product = item['product'] as Map<String, dynamic>;
    final quantity = item['quantity'] as int;
    final unitPrice = (item['unit_price'] as num).toDouble();
    final subtotal = (item['subtotal'] as num).toDouble();

    return Dismissible(
      key: Key(item['id']),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeItem(index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.delete_rounded,
          color: AppColors.error,
          size: 28,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.glassBorder.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            // Product image
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    AppColors.gradientPurple.withValues(alpha: 0.15),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.shopping_bag_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),

            const SizedBox(width: 14),

            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'],
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${unitPrice.toStringAsFixed(2)} each',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Quantity controls
                  Row(
                    children: [
                      _buildQuantityButton(
                        icon: Icons.remove,
                        onTap: () => _updateQuantity(index, quantity - 1),
                        enabled: quantity > 1,
                      ),
                      Container(
                        width: 40,
                        alignment: Alignment.center,
                        child: Text(
                          '$quantity',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _buildQuantityButton(
                        icon: Icons.add,
                        onTap: () => _updateQuantity(index, quantity + 1),
                        enabled: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Subtotal
            Text(
              '\$${subtotal.toStringAsFixed(2)}',
              style: TextStyle(
                color: AppColors.success,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: enabled ? AppColors.primary : AppColors.textMuted,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Summary rows
            _buildSummaryRow('Subtotal', '\$${_subtotal.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _buildSummaryRow('Tax (8%)', '\$${_tax.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            Divider(color: AppColors.glassBorder.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Total',
              '\$${_total.toStringAsFixed(2)}',
              isTotal: true,
            ),

            const SizedBox(height: 20),

            // Checkout button
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutScreen(
                      cartItems: _cartItems,
                      subtotal: _subtotal,
                      tax: _tax,
                      total: _total,
                    ),
                  ),
                ).then((_) {
                  _loadCart();
                  widget.onCartUpdated?.call();
                });
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Proceed to Checkout',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? AppColors.success : AppColors.textPrimary,
            fontSize: isTotal ? 22 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
