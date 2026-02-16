// ============================================================
// checkout_screen.dart - Premium Checkout & Success
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double subtotal;
  final double tax;
  final double total;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> with TickerProviderStateMixin {
  String _selectedPayment = 'apple_pay';
  bool _isProcessing = false;
  bool _isSuccess = false;
  Map<String, dynamic>? _order;

  // Animations
  late AnimationController _successController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'apple_pay', 'name': 'Apple Pay', 'icon': Icons.apple},
    {'id': 'card', 'name': 'Credit Card', 'icon': Icons.credit_card},
    {'id': 'wallet', 'name': 'SoApp Wallet', 'icon': Icons.account_balance_wallet},
  ];

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _successController.dispose();
    super.dispose();
  }

  Future<void> _processCheckout() async {
    if (_isProcessing) return;
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    await Future.delayed(const Duration(milliseconds: 1500)); // Mock delay

    String? storeId;
    if (widget.cartItems.isNotEmpty) {
      final product = widget.cartItems.first['product'];
      storeId = product['store_id'];
    }

    final result = await ApiService.checkout(
      paymentMethod: _selectedPayment,
      storeId: storeId,
    );

    if (mounted) {
      if (result['success']) {
        HapticFeedback.heavyImpact();
        setState(() {
          _isSuccess = true;
          _order = result['order'];
        });
        _successController.forward();
      } else {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Failed')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSuccess) return _buildSuccessScreen();

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: AppColors.textSlate900),
        title: Text('Checkout', style: AppTextStyles.heading),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildOrderSummary(),
                  const SizedBox(height: 24),
                  _buildPaymentMethods(),
                ],
              ),
            ),
          ),
          _buildPayButton(),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Summary', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...widget.cartItems.map((item) {
             final product = item['product'];
             return Padding(
               padding: const EdgeInsets.only(bottom: 12),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Text('${product['name']} x${item['quantity']}', style: const TextStyle(color: Colors.grey)),
                   Text('\$${item['subtotal']}', style: const TextStyle(fontWeight: FontWeight.w500)),
                 ],
               ),
             );
          }).toList(),
          const Divider(),
          _row('Subtotal', '\$${widget.subtotal.toStringAsFixed(2)}'),
          _row('Tax', '\$${widget.tax.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _row('Total', '\$${widget.total.toStringAsFixed(2)}', isBold: true, color: AppColors.indigo),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color, fontSize: isBold ? 18 : 14)),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Method', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ..._paymentMethods.map((m) {
           final selected = _selectedPayment == m['id'];
           return GestureDetector(
             onTap: () => setState(() => _selectedPayment = m['id']),
             child: Container(
               margin: const EdgeInsets.only(bottom: 10),
               padding: const EdgeInsets.all(16),
               decoration: BoxDecoration(
                 color: selected ? AppColors.indigo.withValues(alpha: 0.05) : Colors.white,
                 borderRadius: BorderRadius.circular(16),
                 border: Border.all(color: selected ? AppColors.indigo : Colors.transparent),
                 boxShadow: selected ? [] : AppColors.cardShadow,
               ),
               child: Row(
                 children: [
                   Icon(m['icon'], color: selected ? AppColors.indigo : Colors.grey),
                   const SizedBox(width: 12),
                   Text(m['name'], style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                   const Spacer(),
                   if (selected) const Icon(Icons.check_circle, color: AppColors.indigo),
                 ],
               ),
             ),
           );
        }).toList(),
      ],
    );
  }

  Widget _buildPayButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
         borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _processCheckout,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.indigo,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: _isProcessing 
              ? const CircularProgressIndicator(color: Colors.white)
              : Text('Pay \$${widget.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SUCCESS / EXIT PASS SCREEN
  // ============================================================
  Widget _buildSuccessScreen() {
    return Scaffold(
      backgroundColor: AppColors.indigo, // Full screen color for premium feel
      body: SafeArea(
        child: Stack(
          children: [
            // Background Patterns
            Positioned(top: -100, right: -100, child: _circle(300, Colors.white10)),
            Positioned(bottom: -50, left: -50, child: _circle(200, Colors.white10)),
            
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Animated Checkmark
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded, color: AppColors.indigo, size: 60),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Payment Successful!', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Order #${_order?['order_number'] ?? '0000'}', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  
                  const SizedBox(height: 40),
                  
                  // EXIT PASS TICKET
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'EXIT PASS',
                              style: TextStyle(
                                letterSpacing: 4,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            // QR Code Placeholder
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black12, width: 2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.qr_code_2_rounded, size: 180, color: Colors.black),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Scan at Exit Gate',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const Text(
                              'Valid for 15 minutes',
                              style: TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // View Bill Button
                  OutlinedButton(
                    onPressed: () {}, // Open bill logic
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('View Bill', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text('Back to Home', style: TextStyle(color: Colors.white70)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _circle(double size, Color color) {
    return Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}
