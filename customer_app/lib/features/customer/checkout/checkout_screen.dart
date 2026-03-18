// ============================================================
// checkout_screen.dart - Premium Checkout Flow
// ============================================================
// Shows order summary + payment method selection.
// On success, navigates to ReceiptScreen.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/features/customer/checkout/receipt_screen.dart';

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

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPayment = 'upi';
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'upi', 'name': 'UPI', 'icon': Icons.currency_rupee_rounded},
    {'id': 'apple_pay', 'name': 'Apple Pay', 'icon': Icons.apple},
    {'id': 'card', 'name': 'Credit Card', 'icon': Icons.credit_card},
    {'id': 'wallet', 'name': 'SoApp Wallet', 'icon': Icons.account_balance_wallet},
  ];

  Future<void> _processCheckout() async {
    if (_isProcessing) return;
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    String? storeId;
    if (widget.cartItems.isNotEmpty) {
      final product = widget.cartItems.first['product'];
      storeId = product?['store_id'];
    }

    final result = await ApiService.checkout(
      paymentMethod: _selectedPayment,
      storeId: storeId,
    );

    if (mounted) {
      if (result['success']) {
        HapticFeedback.heavyImpact();
        final orderData = result['order'] as Map<String, dynamic>? ?? {};
        final receiptData = result['receipt'] as Map<String, dynamic>? ?? {};

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ReceiptScreen(
              orderData: orderData,
              receiptData: receiptData,
            ),
          ),
        );
      } else {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Checkout failed')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                   Expanded(
                     child: Text(
                       '${product['name']} x${item['quantity']}',
                       style: const TextStyle(color: Colors.grey),
                       overflow: TextOverflow.ellipsis,
                     ),
                   ),
                   const SizedBox(width: 8),
                   Text('₹${item['subtotal']}', style: const TextStyle(fontWeight: FontWeight.w500)),
                 ],
               ),
             );
          }),
          const Divider(),
          _row('Subtotal', '₹${widget.subtotal.toStringAsFixed(2)}'),
          _row('Tax', '₹${widget.tax.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _row('Total', '₹${widget.total.toStringAsFixed(2)}', isBold: true, color: AppColors.indigo),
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
                   Icon(m['icon'] as IconData, color: selected ? AppColors.indigo : Colors.grey),
                   const SizedBox(width: 12),
                   Text(m['name'] as String, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                   const Spacer(),
                   if (selected) const Icon(Icons.check_circle, color: AppColors.indigo),
                 ],
               ),
             ),
           );
        }),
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
              : Text('Pay ₹${widget.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
