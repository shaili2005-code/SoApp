// ============================================================
// scan_product_screen.dart - Retail Scan & Go
// ============================================================

import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/services/nfc_service.dart';
import 'package:soapp/utils/theme.dart';

class ScanProductScreen extends StatefulWidget {
  final Function(Map<String, dynamic>)? onProductScanned;

  const ScanProductScreen({super.key, this.onProductScanned});

  @override
  State<ScanProductScreen> createState() => _ScanProductScreenState();
}

class _ScanProductScreenState extends State<ScanProductScreen>
    with TickerProviderStateMixin {
  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  // State
  bool _isScanning = false;
  bool _nfcAvailable = false;
  bool _useSimulation = false;
  Map<String, dynamic>? _scannedProduct;
  bool _showProductDetails = false;
  bool _addingToCart = false;
  
  // Cart Preview Data
  int _cartItemCount = 0;
  double _cartTotal = 0.0;

  // Demo products
  final List<Map<String, dynamic>> _demoProducts = [
    {'id': 'prod_1', 'name': 'Organic Fresh Milk', 'price': 4.99, 'category': 'Dairy', 'image': 'assets/product_placeholder.png'},
    {'id': 'prod_2', 'name': 'Sourdough Bread', 'price': 6.49, 'category': 'Bakery', 'image': 'assets/product_placeholder.png'},
    {'id': 'prod_3', 'name': 'Premium Coffee', 'price': 14.99, 'category': 'Beverages', 'image': 'assets/product_placeholder.png'},
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkNfcAvailability();
    _loadCartPreview();
    
    // Auto-start scanning on entry
    WidgetsBinding.instance.addPostFrameCallback((_) => _startNfcScan());
  }
  
  Future<void> _loadCartPreview() async {
    final result = await ApiService.getCart();
    if (result['success'] && mounted) {
      setState(() {
        final cart = result['cart'];
        _cartItemCount = cart['item_count'] ?? 0;
        _cartTotal = (cart['total'] ?? 0.0).toDouble();
      });
    }
  }

  Future<void> _checkNfcAvailability() async {
    if (kIsWeb) {
      setState(() => _useSimulation = true);
      return;
    }
    
    final available = await NfcService.isAvailable();
    setState(() {
      _nfcAvailable = available;
      _useSimulation = !available;
    });
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutQuad),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _startNfcScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _showProductDetails = false;
    });

    if (_useSimulation) {
      await _simulateScan();
      return;
    }

    await NfcService.startSession(
      onTagRead: (tagId) async {
        HapticFeedback.mediumImpact();
        await _lookupProductByTag(tagId);
      },
      onError: (error) {
        setState(() => _isScanning = false);
        _showError(error);
      },
    );
  }

  Future<void> _lookupProductByTag(String tagId) async {
    final result = await ApiService.scanProduct(tagId: tagId);
    await NfcService.stopSession();
    
    if (result['success'] && result['product'] != null) {
      setState(() {
        _isScanning = false;
        _scannedProduct = result['product'];
        _showProductDetails = true;
      });
      _slideController.forward();
    } else {
      setState(() => _isScanning = false);
      _showError(result['message'] ?? 'Product not found');
      // Restart scan after delay
      Future.delayed(const Duration(seconds: 2), _startNfcScan);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _simulateScan() async {
    // Simulate finding a tag after 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    final random = Random();
    final product = _demoProducts[random.nextInt(_demoProducts.length)];

    HapticFeedback.mediumImpact();

    setState(() {
      _isScanning = false;
      _scannedProduct = product;
      _showProductDetails = true;
    });

    _slideController.forward();
  }

  Future<void> _addToCart() async {
    if (_scannedProduct == null || _addingToCart) return;

    HapticFeedback.selectionClick();
    setState(() => _addingToCart = true);

    await Future.delayed(const Duration(milliseconds: 600)); // Mock delay
    await ApiService.addToCart(productId: _scannedProduct!['id']);

    if (mounted) {
      setState(() {
        _addingToCart = false;
        _cartItemCount++; // Optimistic update
        _cartTotal += (_scannedProduct!['price'] as num).toDouble();
      });

      widget.onProductScanned?.call(_scannedProduct!);

      _slideController.reverse();
      setState(() {
        _showProductDetails = false;
        _scannedProduct = null;
      });
      
      // Auto-restart scan
      Future.delayed(const Duration(milliseconds: 500), _startNfcScan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Camera background
      body: Stack(
        children: [
          // 1. Camera View Information (Simulated)
          Center(
             child: Column(
               mainAxisAlignment: MainAxisAlignment.center,
               children: [
                 Icon(Icons.nfc_rounded, size: 80, color: Colors.white.withOpacity(0.3)),
                 const SizedBox(height: 16),
                 Text(
                   _isScanning ? 'Hold near product tag' : 'Processing...',
                   style: const TextStyle(color: Colors.white70, fontSize: 16),
                 ),
               ],
             ),
          ),
          
          // 2. Scan Frame
          Center(child: _buildScanFrame()),

          // 3. Top Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   CircleAvatar(
                     backgroundColor: Colors.black45,
                     child: IconButton(
                       icon: const Icon(Icons.close, color: Colors.white),
                       onPressed: () => Navigator.pop(context),
                     ),
                   ),
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                     decoration: BoxDecoration(
                       color: Colors.black45,
                       borderRadius: BorderRadius.circular(20),
                     ),
                     child: const Row(
                       children: [
                         Icon(Icons.flash_off_rounded, color: Colors.white, size: 16),
                         SizedBox(width: 4),
                         Text('Flash Off', style: TextStyle(color: Colors.white, fontSize: 12)),
                       ],
                     ),
                   ),
                ],
              ),
            ),
          ),

          // 4. Live Cart Widget (Bottom)
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: _buildLiveCart(),
          ),

          // 5. Product Detail Sheet
          if (_showProductDetails)
            _buildProductOverlay(),
        ],
      ),
    );
  }

  Widget _buildScanFrame() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isScanning ? _pulseAnimation.value : 1.0,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Stack(
               children: [
                 // Corner accents
                 Positioned(top: -2, left: -2, child: _corner()),
                 Positioned(top: -2, right: -2, child: RotatedBox(quarterTurns: 1, child: _corner())),
                 Positioned(bottom: -2, left: -2, child: RotatedBox(quarterTurns: 3, child: _corner())),
                 Positioned(bottom: -2, right: -2, child: RotatedBox(quarterTurns: 2, child: _corner())),
               ],
            ),
          ),
        );
      },
    );
  }

  Widget _corner() {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.primary, width: 4),
          left: BorderSide(color: AppColors.primary, width: 4),
        ),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(4)), // Sharp inner, rounded outer
      ),
    );
  }
  
  Widget _buildLiveCart() {
    if (_cartItemCount == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.shopping_bag_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cart Total', style: AppTextStyles.caption),
              Text(
                '₹${_cartTotal.toStringAsFixed(2)}', 
                style: AppTextStyles.heading.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const Spacer(),
          Text('$_cartItemCount Items', style: AppTextStyles.subheading),
        ],
      ),
    );
  }

  Widget _buildProductOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Product Info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Container(
                       width: 80, 
                       height: 80,
                       decoration: BoxDecoration(
                         color: AppColors.surfaceAlt,
                         borderRadius: BorderRadius.circular(12),
                       ),
                       child: Icon(Icons.image_rounded, size: 32, color: AppColors.textMuted),
                     ),
                     const SizedBox(width: 16),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(
                             _scannedProduct?['name'] ?? '',
                             style: AppTextStyles.heading,
                             maxLines: 2,
                           ),
                           const SizedBox(height: 4),
                           Text(
                             _scannedProduct?['category'] ?? 'General',
                             style: AppTextStyles.caption,
                           ),
                           const SizedBox(height: 8),
                           Text(
                             '₹${_scannedProduct?['price'] ?? 0.0}',
                             style: AppTextStyles.display.copyWith(fontSize: 24, color: AppColors.primary),
                           ),
                         ],
                       ),
                     ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _slideController.reverse();
                          setState(() {
                             _showProductDetails = false;
                             _scannedProduct = null;
                             // Restart scan
                             _startNfcScan();
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Cancel', style: TextStyle(color: AppColors.textPrimary)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _addToCart,
                        style: ElevatedButton.styleFrom(
                           backgroundColor: AppColors.primary,
                           padding: const EdgeInsets.symmetric(vertical: 16),
                           elevation: 0,
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _addingToCart
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Add to Cart'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
