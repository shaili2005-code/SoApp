import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  void _increment() => setState(() => _quantity++);
  void _decrement() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final hasImage = product['image_url'] != null && product['image_url'].toString().isNotEmpty;
    final price = product['price'] is num ? '\$${product['price']}' : product['price'].toString();
    final description = product['description'] ?? 'No description available for this product.';
    final category = product['category'] ?? 'General';
    final sku = product['sku'] ?? 'N/A';

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // ============================================================
          // APP BAR & IMAGE
          // ============================================================
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.arrow_back, color: Colors.black),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: hasImage
                    ? BoxDecoration(
                        color: AppColors.surfaceAlt,
                        image: DecorationImage(
                          image: NetworkImage(product['image_url']),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const BoxDecoration(color: AppColors.surfaceAlt),
                child: !hasImage
                    ? Center(
                        child: Hero(
                          tag: 'product_img_${product['id'] ?? product['name']}',
                          child: Icon(Icons.image_not_supported_rounded, size: 100, color: AppColors.textMuted),
                        ),
                      )
                    : null,
              ),
            ),
          ),

          // ============================================================
          // CONTENT
          // ============================================================
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Brand
                    Text(
                      product['name'], 
                      style: AppTextStyles.display.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            category.toUpperCase(),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'SKU: $sku', 
                          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Price Row
                    Row(
                      children: [
                        Text(
                          price,
                          style: AppTextStyles.display.copyWith(fontSize: 28),
                        ),
                        const Spacer(),
                        Container(
                           decoration: BoxDecoration(
                             color: AppColors.surfaceAlt,
                             borderRadius: BorderRadius.circular(12),
                           ),
                           child: Row(
                             children: [
                               IconButton(
                                 onPressed: _decrement,
                                 icon: Icon(Icons.remove, color: AppColors.primary),
                               ),
                               Text(
                                 '$_quantity',
                                 style: AppTextStyles.heading.copyWith(fontSize: 18),
                               ),
                               IconButton(
                                 onPressed: _increment,
                                 icon: Icon(Icons.add, color: AppColors.primary),
                               ),
                             ],
                           ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 16),
                    
                    // Details Sections
                    _buildSection('Product Details', description),
                    const SizedBox(height: 24),
                    _buildSection('Ingredients', '100% Natural Ingredients. (Placeholder)'),
                    
                    const SizedBox(height: 100), // Spacing for bottom bar
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
      
      // ============================================================
      // BOTTOM BAR
      // ============================================================
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () async {
              final result = await ApiService.addToCart(
                productId: product['id'],
                quantity: _quantity,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['success']
                        ? 'Added $_quantity item${_quantity > 1 ? 's' : ''} to cart'
                        : (result['message'] ?? 'Failed to add to cart')),
                    duration: const Duration(seconds: 1),
                    backgroundColor: result['success'] ? AppColors.success : AppColors.error,
                  ),
                );
                if (result['success']) Navigator.pop(context, true);
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Add to Cart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.heading.copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(
          content,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.5),
        ),
      ],
    );
  }
}
