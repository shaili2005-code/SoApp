// ============================================================
// products_screen.dart - Product & Inventory Management
// ============================================================
// Traditional retail store with NFC/RFID
// Features:
// - Product listing with NFC tag status
// - Stock management (+ / -)
// - Link products to NFC tags
// - Category tabs & search
// - Add/Edit/View product dialogs
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/api_service.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFFF59E0B);
  static const Color primaryLight = Color(0xFFFBBF24);
  
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _viewMode = 'grid'; // 'grid' or 'list'
  
  bool _isLoading = true;
  List<Map<String, dynamic>> _products = [];

  final List<String> _categories = ['All', 'Dairy', 'Bakery', 'Fruits', 'Vegetables', 'Grains', 'Meat', 'Beverages', 'Snacks', 'Household'];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final result = await ApiService.getStoreProducts(
        category: _selectedCategory == 'All' ? null : _selectedCategory,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );
      
      if (result['success'] && mounted) {
        setState(() {
          _products = List<Map<String, dynamic>>.from(result['products']).map((p) {
             // Map backend fields to frontend UI expectation
             return {
               'id': p['id'],
               'name': p['name'],
               'price': (p['price'] as num).toDouble(),
               'stock': p['stock_quantity'],
               'category': p['category'] ?? 'General',
               'icon': _getCategoryIcon(p['category']),
               'nfcLinked': p['nfc_tag_id'] != null,
               'nfcTagId': p['nfc_tag_id'],
               'sku': p['sku'],
               'soldToday': 0, // Need separate stats endpoint for this if critical
             };
          }).toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading products: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  IconData _getCategoryIcon(String? category) {
    switch (category) {
      case 'Dairy': return Icons.local_drink;
      case 'Bakery': return Icons.bakery_dining;
      case 'Fruits': return Icons.apple;
      case 'Vegetables': return Icons.eco;
      case 'Grains': return Icons.grain;
      case 'Meat': return Icons.restaurant;
      case 'Beverages': return Icons.local_cafe;
      case 'Snacks': return Icons.fastfood;
      case 'Household': return Icons.cleaning_services;
      default: return Icons.inventory_2;
    }
  }

  List<Map<String, dynamic>> get _filteredProducts {
    // Since we are fetching filtered data from API, we can just return _products
    // But for better UX (instant search while typing), we can keep local filtering
    // and debounce the API call. For now, let's just return _products as we
    // will trigger _loadProducts() on change.
    
    // Actually, local filtering is smoother for small datasets.
    return _products.where((p) {
      final matchesSearch = p['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           p['sku'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || p['category'] == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  int get _lowStockCount => _products.where((p) => (p['stock'] as int) < 10).length;
  int get _unlinkedCount => _products.where((p) => p['nfcLinked'] == false).length;

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: primaryColor));
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildStatsBar(),
          const SizedBox(height: 20),
          _buildFilters(),
          const SizedBox(height: 20),
          _buildCategoryTabs(),
          const SizedBox(height: 20),
          _viewMode == 'grid' ? _buildProductsGrid() : _buildProductsList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Products & Inventory',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_products.length} products • ${_lowStockCount} low stock',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ],
        ),
        Row(
          children: [
            // View toggle
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A35),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF252540)),
              ),
              child: Row(
                children: [
                  _viewToggleButton(Icons.grid_view_rounded, 'grid'),
                  _viewToggleButton(Icons.view_list_rounded, 'list'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _showAddProductDialog,
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _viewToggleButton(IconData icon, String mode) {
    final isSelected = _viewMode == mode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _viewMode = mode),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor.withValues(alpha: 0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: isSelected ? primaryColor : Colors.white54, size: 20),
        ),
      ),
    );
  }

  Widget _buildStatsBar() {
    return Row(
      children: [
        _buildStatChip(
          Icons.inventory_2_rounded,
          '${_products.length}',
          'Total',
          const Color(0xFF6366F1),
        ),
        const SizedBox(width: 12),
        _buildStatChip(
          Icons.warning_amber_rounded,
          '$_lowStockCount',
          'Low Stock',
          const Color(0xFFEF4444),
        ),
        const SizedBox(width: 12),
        _buildStatChip(
          Icons.nfc_rounded,
          '${_products.length - _unlinkedCount}',
          'NFC Linked',
          const Color(0xFF22C55E),
        ),
        const SizedBox(width: 12),
        _buildStatChip(
          Icons.link_off_rounded,
          '$_unlinkedCount',
          'Unlinked',
          primaryColor,
        ),
      ],
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        // Search
        Expanded(
          flex: 3,
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A35),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF252540)),
            ),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by name or SKU...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                prefixIcon: Icon(Icons.search, color: primaryColor, size: 20),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Sort dropdown
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF252540)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: 'Name',
              dropdownColor: const Color(0xFF1A1A35),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              icon: Icon(Icons.sort, color: primaryColor, size: 18),
              items: ['Name', 'Price', 'Stock', 'Sales'].map((s) {
                return DropdownMenuItem(value: s, child: Text('Sort: $s'));
              }).toList(),
              onChanged: (_) {},
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          final count = cat == 'All' 
              ? _products.length 
              : _products.where((p) => p['category'] == cat).length;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _selectedCategory = cat),
                borderRadius: BorderRadius.circular(8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(colors: [primaryColor, primaryLight])
                        : null,
                    color: isSelected ? null : const Color(0xFF1A1A35),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : const Color(0xFF252540),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? Colors.white.withValues(alpha: 0.2) 
                              : const Color(0xFF252540),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white54,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductsGrid() {
    if (_filteredProducts.isEmpty) {
      return _buildEmptyState();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200 ? 4 : constraints.maxWidth > 800 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.72,
          ),
          itemCount: _filteredProducts.length,
          itemBuilder: (context, index) => _buildProductCard(_filteredProducts[index]),
        );
      },
    );
  }

  Widget _buildProductsList() {
    if (_filteredProducts.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Column(
        children: _filteredProducts.asMap().entries.map((entry) {
          final index = entry.key;
          final product = entry.value;
          return Column(
            children: [
              _buildProductListItem(product),
              if (index < _filteredProducts.length - 1)
                const Divider(color: Color(0xFF252540), height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(60),
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.white.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              'No products found',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final bool lowStock = (product['stock'] as int) < 10;
    final bool nfcLinked = product['nfcLinked'] as bool;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showProductDetails(product),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: lowStock 
                  ? const Color(0xFFEF4444).withValues(alpha: 0.5) 
                  : const Color(0xFF252540),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image section
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            primaryColor.withValues(alpha: 0.15),
                            primaryColor.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Center(
                        child: Icon(
                          product['icon'] as IconData,
                          size: 48,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    // NFC status badge
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: nfcLinked 
                              ? const Color(0xFF22C55E).withValues(alpha: 0.9)
                              : const Color(0xFFEF4444).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              nfcLinked ? Icons.nfc_rounded : Icons.link_off_rounded,
                              color: Colors.white,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              nfcLinked ? 'NFC' : 'No Tag',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Low stock warning
                    if (lowStock)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.warning_rounded,
                            color: Colors.white,
                            size: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Product info
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product['sku'],
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹${(product['price'] as double).toStringAsFixed(0)}',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: lowStock 
                                ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                                : const Color(0xFF252540),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${product['stock']} in stock',
                            style: TextStyle(
                              color: lowStock ? const Color(0xFFEF4444) : Colors.white60,
                              fontSize: 11,
                              fontWeight: lowStock ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Quick actions
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF252540).withValues(alpha: 0.5),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickAction(
                      Icons.remove,
                      () => _updateStock(product, -1),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A35),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${product['stock']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _buildQuickAction(
                      Icons.add,
                      () => _updateStock(product, 1),
                    ),
                    const SizedBox(width: 8),
                    _buildQuickAction(
                      Icons.edit_outlined,
                      () => _showEditProductDialog(product),
                      color: primaryColor,
                    ),
                    if (!nfcLinked)
                      _buildQuickAction(
                        Icons.nfc_rounded,
                        () => _showLinkNfcDialog(product),
                        color: const Color(0xFF6366F1),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, VoidCallback onTap, {Color? color}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: (color ?? Colors.white).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: color ?? Colors.white70, size: 16),
        ),
      ),
    );
  }

  Widget _buildProductListItem(Map<String, dynamic> product) {
    final bool lowStock = (product['stock'] as int) < 10;
    final bool nfcLinked = product['nfcLinked'] as bool;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showProductDetails(product),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(product['icon'] as IconData, color: primaryColor, size: 24),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          product['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: nfcLinked 
                                ? const Color(0xFF22C55E).withValues(alpha: 0.15)
                                : const Color(0xFFEF4444).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                nfcLinked ? Icons.nfc_rounded : Icons.link_off,
                                color: nfcLinked ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                size: 10,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                nfcLinked ? 'NFC' : 'No Tag',
                                style: TextStyle(
                                  color: nfcLinked ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${product['sku']} • ${product['category']}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${(product['price'] as double).toStringAsFixed(0)}',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${product['soldToday']} sold today',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Stock controls
              Row(
                children: [
                  _buildQuickAction(Icons.remove, () => _updateStock(product, -1)),
                  Container(
                    width: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: lowStock 
                          ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                          : const Color(0xFF252540),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${product['stock']}',
                      style: TextStyle(
                        color: lowStock ? const Color(0xFFEF4444) : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  _buildQuickAction(Icons.add, () => _updateStock(product, 1)),
                ],
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => _showEditProductDialog(product),
                icon: Icon(Icons.edit_outlined, color: primaryColor, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateStock(Map<String, dynamic> product, int delta) {
    setState(() {
      final newStock = (product['stock'] as int) + delta;
      if (newStock >= 0) {
        product['stock'] = newStock;
      }
    });
  }

  void _showProductDetails(Map<String, dynamic> product) {
    final bool nfcLinked = product['nfcLinked'] as bool;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with icon
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor.withValues(alpha: 0.2), primaryColor.withValues(alpha: 0.05)],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(product['icon'] as IconData, color: primaryColor, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${product['sku']} • ${product['category']}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              // Details
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _detailRow('Price', '₹${(product['price'] as double).toStringAsFixed(0)}'),
                    _detailRow('Stock', '${product['stock']} units'),
                    _detailRow('Sold Today', '${product['soldToday']} units'),
                    _detailRow('Product ID', product['id']),
                    const Divider(color: Color(0xFF252540), height: 24),
                    // NFC Status
                    Row(
                      children: [
                        Text('NFC Tag:', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: nfcLinked 
                                ? const Color(0xFF22C55E).withValues(alpha: 0.15)
                                : const Color(0xFFEF4444).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                nfcLinked ? Icons.check_circle : Icons.cancel,
                                color: nfcLinked ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                nfcLinked ? product['nfcTagId'] : 'Not Linked',
                                style: TextStyle(
                                  color: nfcLinked ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF252540),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    if (!nfcLinked)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showLinkNfcDialog(product);
                          },
                          icon: const Icon(Icons.nfc_rounded, size: 18),
                          label: const Text('Link NFC Tag'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF6366F1),
                            side: const BorderSide(color: Color(0xFF6366F1)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    if (!nfcLinked) const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showEditProductDialog(product);
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Product'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showAddProductDialog() {
    _showProductFormDialog(null, 'Add New Product');
  }

  void _showEditProductDialog(Map<String, dynamic> product) {
    _showProductFormDialog(product, 'Edit Product');
  }

  void _showProductFormDialog(Map<String, dynamic>? product, String title) {
    final nameController = TextEditingController(text: product?['name'] ?? '');
    final priceController = TextEditingController(text: product?['price']?.toString() ?? '');
    final stockController = TextEditingController(text: product?['stock']?.toString() ?? '');
    final skuController = TextEditingController(text: product?['sku'] ?? '');
    String selectedCategory = product?['category'] ?? 'Dairy';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A35),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(product == null ? Icons.add_box_rounded : Icons.edit_rounded, color: primaryColor),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(color: Colors.white)),
            ],
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildFormField('Product Name', nameController, Icons.inventory_2_outlined),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildFormField('Price (₹)', priceController, Icons.currency_rupee, isNumber: true)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildFormField('Stock', stockController, Icons.numbers, isNumber: true)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildFormField('SKU Code', skuController, Icons.qr_code_rounded),
                  const SizedBox(height: 16),
                  // Category dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF252540),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCategory,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF252540),
                        style: const TextStyle(color: Colors.white),
                        icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
                        items: _categories.where((c) => c != 'All').map((cat) {
                          return DropdownMenuItem(value: cat, child: Text(cat));
                        }).toList(),
                        onChanged: (value) => setDialogState(() => selectedCategory = value!),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
            actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text) ?? 0;
                final stock = int.tryParse(stockController.text) ?? 0;
                final sku = skuController.text.trim();
                
                if (name.isEmpty || sku.isEmpty || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill valid details'), backgroundColor: Colors.red),
                  );
                  return;
                }
                
                Navigator.pop(context); // Close dialog
                setState(() => _isLoading = true);

                bool success = false;
                String message = '';

                if (product == null) {
                  // Add new product
                  final result = await ApiService.createStoreProduct({
                    'name': name,
                    'price': price,
                    'stock_quantity': stock,
                    'category': selectedCategory,
                    'sku': sku,
                    'is_active': true,
                  });
                  success = result['success'];
                  message = result['message'] ?? (success ? 'Product added!' : 'Failed');
                } else {
                  // Edit existing (Implement update endpoint call here)
                  // For now, let's focus on Add Product as verified in task
                   final result = await ApiService.updateStoreProduct(product['id'], {
                    'name': name,
                    'price': price,
                    'stock_quantity': stock,
                    'category': selectedCategory,
                    'sku': sku,
                    'nfc_tag_id': product['nfcTagId'],
                  });
                  success = result['success'];
                  message = result['message'] ?? (success ? 'Product updated!' : 'Failed');
                }
                
                if (success) {
                   _loadProducts(); // Reload list
                } else {
                   setState(() => _isLoading = false);
                }

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(message),
                      backgroundColor: success ? const Color(0xFF22C55E) : Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(product == null ? 'Add Product' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        prefixIcon: Icon(icon, color: primaryColor, size: 20),
        filled: true,
        fillColor: const Color(0xFF252540),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryColor),
        ),
      ),
    );
  }

  void _showLinkNfcDialog(Map<String, dynamic> product) {
    final tagController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.nfc_rounded, color: Color(0xFF6366F1)),
            ),
            const SizedBox(width: 12),
            const Text('Link NFC Tag', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Link an NFC tag to "${product['name']}"',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: tagController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'NFC Tag ID',
                  hintText: 'e.g., NFC-XXXXXX',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                  labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  prefixIcon: const Icon(Icons.nfc_rounded, color: Color(0xFF6366F1), size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.qr_code_scanner, color: primaryColor),
                    onPressed: () {
                      // Simulate scanning
                      tagController.text = 'NFC-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
                    },
                  ),
                  filled: true,
                  fillColor: const Color(0xFF252540),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF6366F1), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap the scan icon or enter the tag ID manually',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          ),
          ElevatedButton.icon(
            onPressed: () {
              if (tagController.text.isNotEmpty) {
                setState(() {
                  product['nfcLinked'] = true;
                  product['nfcTagId'] = tagController.text;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.white),
                        const SizedBox(width: 10),
                        Text('NFC tag linked to ${product['name']}'),
                      ],
                    ),
                    backgroundColor: const Color(0xFF22C55E),
                  ),
                );
              }
            },
            icon: const Icon(Icons.link_rounded, size: 18),
            label: const Text('Link Tag'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
