// ============================================================
// cart_screen.dart - Retail Cart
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

  @override
  void initState() {
    super.initState();
    _loadCart();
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
      setState(() {
         _cartItems = [];
         _itemCount = 0;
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

    await ApiService.updateCartItem(itemId: item['id'], quantity: newQuantity);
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
           action: SnackBarAction(
             label: 'UNDO',
             onPressed: () async {
               // Re-add the item via API
               final result = await ApiService.addToCart(
                 productId: item['product']['id'],
                 quantity: item['quantity'] ?? 1,
               );
               if (result['success']) {
                 setState(() {
                   _cartItems.insert(index.clamp(0, _cartItems.length), item);
                   _recalculateTotals();
                 });
                 widget.onCartUpdated?.call();
               }
             },
           ),
         ),
       );
    }
  }

  void _recalculateTotals() {
    _subtotal = _cartItems.fold(0.0, (sum, item) => sum + (item['subtotal'] as num).toDouble());
    _itemCount = _cartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));
    _tax = _subtotal * 0.08;
    _total = _subtotal + _tax;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    if (_cartItems.isEmpty) return _buildEmptyCart();

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt, // Light grey background for contrast
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Cart', style: AppTextStyles.heading),
            Text('$_itemCount items', style: AppTextStyles.caption),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ApiService.clearCart();
              _loadCart();
              widget.onCartUpdated?.call();
            },
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _cartItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _buildCartItem(_cartItems[index], index),
            ),
          ),
          _buildCheckoutBar(),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('My Cart')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shopping_cart_outlined, size: 60, color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            Text("Your cart is empty", style: AppTextStyles.heading),
            const SizedBox(height: 8),
            Text(
              "Start scanning items to add them here", 
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Start Shopping'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    final product = item['product'];
    final quantity = item['quantity'];
    final price = item['unit_price'];

    return Dismissible(
      key: Key(item['id']),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeItem(index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
             BoxShadow(
               color: Colors.black.withOpacity(0.05),
               blurRadius: 10,
               offset: const Offset(0, 2),
             ),
          ],
        ),
        child: Row(
          children: [
            // Product Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                 color: AppColors.surfaceAlt,
                 borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.image_not_supported_rounded, color: AppColors.textMuted),
            ),
            const SizedBox(width: 16),
            
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['name'], style: AppTextStyles.subheading.copyWith(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('\$${price}', style: AppTextStyles.caption),
                ],
              ),
            ),
            
            // Quantity Controls
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(8),
                color: AppColors.surfaceAlt.withOpacity(0.3),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => _updateQuantity(index, quantity - 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Icon(Icons.remove, size: 16, color: AppColors.primary),
                    ),
                  ),
                  Text('$quantity', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  InkWell(
                    onTap: () => _updateQuantity(index, quantity + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Icon(Icons.add, size: 16, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Total Price
            Text(
              '\$${(price * quantity).toStringAsFixed(2)}',
              style: AppTextStyles.price.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutBar() {
     return Container(
       padding: const EdgeInsets.all(24),
       decoration: BoxDecoration(
         color: Colors.white,
         borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
         boxShadow: [
           BoxShadow(
             color: Colors.black.withOpacity(0.05),
             blurRadius: 20,
             offset: const Offset(0, -5),
           ),
         ],
       ),
       child: SafeArea(
         top: false,
         child: Column(
           mainAxisSize: MainAxisSize.min,
           children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text('Item Total', style: AppTextStyles.body),
                 Text('\$${_subtotal.toStringAsFixed(2)}', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold)),
               ],
             ),
             const SizedBox(height: 8),
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text('Taxes', style: AppTextStyles.body),
                 Text('\$${_tax.toStringAsFixed(2)}', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold)),
               ],
             ),
             const Padding(
               padding: EdgeInsets.symmetric(vertical: 16),
               child: Divider(),
             ),
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text('To Pay', style: AppTextStyles.heading),
                 Text('\$${_total.toStringAsFixed(2)}', style: AppTextStyles.display.copyWith(fontSize: 20)),
               ],
             ),
             const SizedBox(height: 24),
             SizedBox(
               width: double.infinity,
               child: ElevatedButton(
                 onPressed: () {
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
                 style: ElevatedButton.styleFrom(
                   padding: const EdgeInsets.symmetric(vertical: 16),
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                   backgroundColor: AppColors.primary, // Orange
                 ),
                 child: const Text('Proceed to Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
               ),
             ),
           ],
         ),
       ),
     );
  }
}
