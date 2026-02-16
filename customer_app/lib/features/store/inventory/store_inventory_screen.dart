import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/features/store/inventory/add_edit_product_sheet.dart';

class StoreInventoryScreen extends StatefulWidget {
  const StoreInventoryScreen({super.key});

  @override
  State<StoreInventoryScreen> createState() => _StoreInventoryScreenState();
}

class _StoreInventoryScreenState extends State<StoreInventoryScreen> {
  bool _isLoading = true;
  List<dynamic> _products = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    final result = await ApiService.getStoreProducts(search: _searchQuery);
    if (mounted) {
      setState(() {
        if (result['success']) {
          _products = result['products'];
        }
        _isLoading = false;
      });
    }
  }

  void _showAddEditSheet({Map<String, dynamic>? product}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditProductSheet(
        product: product,
        onSave: () {
          _loadProducts(); // Refresh list after save
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Inventory', style: AppTextStyles.heading),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProducts,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditSheet(),
        label: const Text('Add Product'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) {
                _searchQuery = val;
                // Debounce could be added here
                _loadProducts();
              },
            ),
          ),

          // List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textMuted),
                            const SizedBox(height: 16),
                            Text('No products found', style: AppTextStyles.subheading),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), // Bottom padding for FAB
                        itemCount: _products.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final product = _products[index];
                          final stock = product['stock_quantity'] ?? 0;
                          final isLowStock = stock < 10;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: AppColors.cardShadow,
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceAlt,
                                  borderRadius: BorderRadius.circular(8),
                                  image: product['image_url'] != null
                                      ? DecorationImage(
                                          image: NetworkImage(product['image_url']),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: product['image_url'] == null
                                    ? const Icon(Icons.image, color: Colors.grey)
                                    : null,
                              ),
                              title: Text(
                                product['name'],
                                style: AppTextStyles.subheading.copyWith(fontSize: 16),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('SKU: ${product['sku'] ?? 'N/A'}', style: AppTextStyles.caption),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text('\$${product['price']}', style: AppTextStyles.price.copyWith(fontSize: 14)),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isLowStock ? AppColors.error.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '$stock in stock',
                                          style: AppTextStyles.caption.copyWith(
                                            color: isLowStock ? AppColors.error : AppColors.success,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                                onPressed: () => _showAddEditSheet(product: product),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
