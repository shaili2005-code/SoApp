// ============================================================
// scan_product_screen.dart - Premium Product Scanner
// ============================================================
// Features:
// - Animated pulsing scan area with glow effects
// - Product info overlay with slide-up animation
// - Quick add-to-cart functionality
// - Recent scans history
// - Mock scan mode for development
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
  late AnimationController _scanLineController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scanLineAnimation;
  late Animation<Offset> _slideAnimation;

  // State
  bool _isScanning = false;
  bool _nfcAvailable = false;
  bool _useSimulation = false; // True for web or devices without NFC
  Map<String, dynamic>? _scannedProduct;
  bool _showProductDetails = false;
  bool _addingToCart = false;

  // Demo products for mock scanning
  final List<Map<String, dynamic>> _demoProducts = [
    {
      'id': 'prod_1',
      'name': 'Organic Fresh Milk',
      'price': 4.99,
      'category': 'Dairy',
      'image_url': null,
    },
    {
      'id': 'prod_2',
      'name': 'Artisan Sourdough Bread',
      'price': 6.49,
      'category': 'Bakery',
      'image_url': null,
    },
    {
      'id': 'prod_3',
      'name': 'Premium Coffee Beans',
      'price': 14.99,
      'category': 'Beverages',
      'image_url': null,
    },
    {
      'id': 'prod_4',
      'name': 'Free Range Eggs (12)',
      'price': 5.99,
      'category': 'Dairy',
      'image_url': null,
    },
    {
      'id': 'prod_5',
      'name': 'Organic Avocados (3)',
      'price': 7.49,
      'category': 'Produce',
      'image_url': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkNfcAvailability();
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
    // Pulse animation for scan button
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Scan line animation
    _scanLineController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanLineController, curve: Curves.easeInOut),
    );

    // Slide up animation for product details
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanLineController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _startNfcScan() async {
    if (_isScanning) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _isScanning = true;
      _showProductDetails = false;
    });

    _scanLineController.repeat();

    // If using simulation (web or no NFC), use mock scan
    if (_useSimulation) {
      await _simulateScan();
      return;
    }

    // Start real NFC session
    await NfcService.startSession(
      onTagRead: (tagId) async {
        _scanLineController.stop();
        _scanLineController.reset();
        HapticFeedback.heavyImpact();
        
        // Look up product by NFC tag ID from backend
        await _lookupProductByTag(tagId);
      },
      onError: (error) {
        _scanLineController.stop();
        _scanLineController.reset();
        setState(() => _isScanning = false);
        
        _showError(error);
      },
    );
  }

  Future<void> _lookupProductByTag(String tagId) async {
    // Call backend to find product linked to this NFC tag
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
      _showError(result['message'] ?? 'Product not found for this tag');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _simulateScan() async {
    // Simulate scan delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Pick a random demo product
    final random = Random();
    final product = _demoProducts[random.nextInt(_demoProducts.length)];

    _scanLineController.stop();
    _scanLineController.reset();

    HapticFeedback.heavyImpact();

    setState(() {
      _isScanning = false;
      _scannedProduct = product;
      _showProductDetails = true;
    });

    _slideController.forward();
  }

  Future<void> _addToCart() async {
    if (_scannedProduct == null || _addingToCart) return;

    HapticFeedback.mediumImpact();
    setState(() => _addingToCart = true);

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    await ApiService.addToCart(
      productId: _scannedProduct!['id'],
    );

    setState(() => _addingToCart = false);

    if (mounted) {
      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text('${_scannedProduct!['name']} added to cart!'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );

      widget.onProductScanned?.call(_scannedProduct!);

      // Reset for next scan
      await Future.delayed(const Duration(milliseconds: 500));
      _slideController.reverse();
      setState(() {
        _showProductDetails = false;
        _scannedProduct = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main scan interface
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header
              _buildHeader(),

              const Spacer(),

              // Scan area
              _buildScanArea(),

              const Spacer(),

              // Instructions
              _buildInstructions(),

              const SizedBox(height: 20),
            ],
          ),
        ),

        // Product details overlay
        if (_showProductDetails && _scannedProduct != null)
          _buildProductOverlay(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scan Product',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hold near NFC tag or barcode',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
        // Manual entry option
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.glassBorder.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_rounded,
                color: AppColors.textSecondary,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Manual',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScanArea() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTap: _startNfcScan,
          child: Transform.scale(
            scale: _isScanning ? 1.0 : _pulseAnimation.value,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isScanning
                      ? AppColors.primary
                      : AppColors.glassBorder.withValues(alpha: 0.5),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: _isScanning ? 0.4 : 0.2),
                    blurRadius: _isScanning ? 50 : 30,
                    spreadRadius: _isScanning ? 10 : 0,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Scanning line animation
                  if (_isScanning)
                    AnimatedBuilder(
                      animation: _scanLineAnimation,
                      builder: (context, child) {
                        return Positioned(
                          top: 30 + (_scanLineAnimation.value * 200),
                          left: 30,
                          right: 30,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.primary,
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.8),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  // Center icon
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isScanning
                            ? Icons.wifi_tethering_rounded
                            : Icons.qr_code_scanner_rounded,
                        size: 70,
                        color:
                            _isScanning ? AppColors.primary : AppColors.textPrimary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isScanning ? 'Scanning...' : 'Tap to Scan',
                        style: TextStyle(
                          color: _isScanning
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.glassBorder.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.nfc_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _useSimulation ? 'Simulation Mode' : 'NFC & Barcode Ready',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _useSimulation 
                    ? 'Tap to simulate a product scan' 
                    : 'Hold phone near product tag',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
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
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 20),

              // Product info
              Row(
                children: [
                  // Product image placeholder
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.2),
                          AppColors.gradientPurple.withValues(alpha: 0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.shopping_bag_rounded,
                      color: AppColors.primary,
                      size: 36,
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Product details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _scannedProduct!['name'],
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _scannedProduct!['category'] ?? 'General',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$${_scannedProduct!['price'].toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Add to cart button
              GestureDetector(
                onTap: _addToCart,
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
                  child: Center(
                    child: _addingToCart
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.add_shopping_cart_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Add to Cart',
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
              ),

              const SizedBox(height: 12),

              // Cancel button
              TextButton(
                onPressed: () {
                  _slideController.reverse();
                  setState(() {
                    _showProductDetails = false;
                    _scannedProduct = null;
                  });
                },
                child: Text(
                  'Scan Another',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
