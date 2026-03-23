// ============================================================
// checkout_screen.dart — Premium Secure Payment
// ============================================================
// Matches reference image:
//   - "Secure Payment" header with back + profile icons
//   - UPI / Credit & Debit Card selector
//   - Total Amount shown clearly
//   - "Confirm & Pay" large blue CTA
//   - "⚡ Fast & Safe Checkout ⚡" caption
//   - Spinner overlay during processing
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/features/customer/checkout/receipt_screen.dart';

// ── Colors ───────────────────────────────────────────────────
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
}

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
  // ── State ──────────────────────────────────────────────────
  String _selectedPayment = 'upi';
  bool _isProcessing = false;

  // ── Payment options matching reference ─────────────────────
  final _paymentOptions = [
    {
      'id': 'upi',
      'label': 'UPI',
      'subtitle': 'Pay via any UPI app',
      'icon': Icons.currency_rupee_rounded,
    },
    {
      'id': 'card',
      'label': 'Credit & Debit Card',
      'subtitle': 'Visa, Mastercard, RuPay',
      'icon': Icons.credit_card_rounded,
    },
  ];

  // ── Process payment ────────────────────────────────────────
  Future<void> _processCheckout() async {
    if (_isProcessing) return;
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    // Get store ID from first cart item
    String? storeId;
    String? storeName;
    if (widget.cartItems.isNotEmpty) {
      final product = widget.cartItems.first['product'] as Map<String, dynamic>?;
      storeId = product?['store_id']?.toString();
    }

    final result = await ApiService.checkout(
      paymentMethod: _selectedPayment,
      storeId: storeId,
      storeName: storeName,
    );

    if (mounted) {
      if (result['success'] == true) {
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
          SnackBar(
            content: Text(result['message'] ?? 'Checkout failed. Please try again.'),
            backgroundColor: const Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ── BUILD ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAmountCard(),
                      const SizedBox(height: 20),
                      _buildOrderSummary(),
                      const SizedBox(height: 20),
                      _buildPaymentMethods(),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // ── Pay Button (pinned bottom) ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildPayButton(),
          ),
          // ── Processing overlay ──
          if (_isProcessing)
            Container(
              color: Colors.black.withAlpha(50),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              ),
            ),
        ],
      ),
    );
  }

  // ── HEADER ─────────────────────────────────────────────────
  Widget _buildHeader() {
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  'Secure Payment',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const Icon(Icons.person_outline_rounded, color: Colors.white, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── AMOUNT CARD ────────────────────────────────────────────
  Widget _buildAmountCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(
            'Total Amount',
            style: GoogleFonts.inter(fontSize: 13, color: _C.textMid, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${widget.total.toStringAsFixed(2)}',
            style: GoogleFonts.inter(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: _C.primary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _summaryPill('${widget.cartItems.length} items'),
              const SizedBox(width: 8),
              _summaryPill('Tax ₹${widget.tax.toStringAsFixed(0)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(fontSize: 12, color: _C.primary, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ── ORDER SUMMARY ──────────────────────────────────────────
  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('In-Store Summary',
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: _C.textDark)),
          const SizedBox(height: 12),
          ...widget.cartItems.map((item) {
            final product = item['product'] as Map<String, dynamic>?;
            final name = product?['name']?.toString() ?? item['product_name']?.toString() ?? 'Product';
            final qty = (item['quantity'] as num?)?.toInt() ?? 1;
            final subtotal = (item['subtotal'] as num?)?.toDouble() ??
                ((item['unit_price'] as num?)?.toDouble() ?? 0) * qty;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$name × $qty',
                      style: GoogleFonts.inter(fontSize: 13, color: _C.textMid),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '₹${subtotal.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _C.textDark),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 20),
          _summaryRow('Subtotal', '₹${widget.subtotal.toStringAsFixed(2)}'),
          _summaryRow('Tax (8%)', '₹${widget.tax.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _summaryRow(
            'Total',
            '₹${widget.total.toStringAsFixed(2)}',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13, color: bold ? _C.textDark : _C.textMid, fontWeight: bold ? FontWeight.w700 : FontWeight.normal)),
          Text(value, style: GoogleFonts.inter(fontSize: bold ? 15 : 13, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: bold ? _C.primary : _C.textDark)),
        ],
      ),
    );
  }

  // ── PAYMENT METHODS ────────────────────────────────────────
  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Method',
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: _C.textDark)),
        const SizedBox(height: 12),
        ..._paymentOptions.map((opt) {
          final id = opt['id'] as String;
          final selected = _selectedPayment == id;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedPayment = id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFEEF4FF) : _C.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? _C.primary : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8)],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected ? _C.primary.withAlpha(20) : const Color(0xFFF0F4FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      opt['icon'] as IconData,
                      color: selected ? _C.primary : _C.textMid,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          opt['label'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: selected ? _C.primary : _C.textDark,
                          ),
                        ),
                        Text(
                          opt['subtitle'] as String,
                          style: GoogleFonts.inter(fontSize: 12, color: _C.textMid),
                        ),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? _C.primary : _C.textLight, width: 2),
                      color: selected ? _C.primary : Colors.transparent,
                    ),
                    child: selected
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── PAY BUTTON ─────────────────────────────────────────────
  Widget _buildPayButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      decoration: BoxDecoration(
        color: _C.card,
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 20, offset: const Offset(0, -8))],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.primary,
                  disabledBackgroundColor: _C.primary.withAlpha(150),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm & Pay  ₹${widget.total.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '⚡ Fast & Safe Checkout ⚡',
              style: GoogleFonts.inter(fontSize: 12, color: _C.textLight, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
