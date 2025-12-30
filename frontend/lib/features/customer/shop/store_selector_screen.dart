// ============================================================
// store_selector_screen.dart - Store Location Picker
// ============================================================
// Features:
// - List of available stores
// - Featured stores section
// - Search functionality
// - Store details with hours
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';

class StoreSelectorScreen extends StatefulWidget {
  final Function(Map<String, dynamic>)? onStoreSelected;
  
  const StoreSelectorScreen({super.key, this.onStoreSelected});

  @override
  State<StoreSelectorScreen> createState() => _StoreSelectorScreenState();
}

class _StoreSelectorScreenState extends State<StoreSelectorScreen>
    with TickerProviderStateMixin {
  // State
  List<Map<String, dynamic>> _stores = [];
  List<Map<String, dynamic>> _featuredStores = [];
  bool _isLoading = true;
  String? _selectedStoreId;
  String _searchQuery = '';
  
  // Animation
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  // Demo stores
  final List<Map<String, dynamic>> _demoStores = [
    {
      'id': 'store_1',
      'name': 'SoApp Downtown',
      'code': 'NYC-001',
      'address': '123 Main Street',
      'city': 'New York',
      'image_url': null,
      'is_featured': true,
      'distance_km': 0.5,
    },
    {
      'id': 'store_2',
      'name': 'SoApp Mall',
      'code': 'NYC-002',
      'address': '456 Shopping Plaza',
      'city': 'New York',
      'image_url': null,
      'is_featured': true,
      'distance_km': 1.2,
    },
    {
      'id': 'store_3',
      'name': 'SoApp Express',
      'code': 'NYC-003',
      'address': '789 Quick Lane',
      'city': 'New York',
      'image_url': null,
      'is_featured': false,
      'distance_km': 2.3,
    },
    {
      'id': 'store_4',
      'name': 'SoApp Midtown',
      'code': 'NYC-004',
      'address': '321 Central Ave',
      'city': 'New York',
      'image_url': null,
      'is_featured': false,
      'distance_km': 3.1,
    },
    {
      'id': 'store_5',
      'name': 'SoApp Brooklyn',
      'code': 'BRK-001',
      'address': '555 Brooklyn Blvd',
      'city': 'Brooklyn',
      'image_url': null,
      'is_featured': false,
      'distance_km': 5.8,
    },
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadStores();
  }

  void _setupAnimations() {
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadStores() async {
    setState(() => _isLoading = true);

    final result = await ApiService.getStores();

    if (result['success'] && mounted) {
      setState(() {
        _stores = List<Map<String, dynamic>>.from(result['stores'] ?? []);
        _featuredStores = _stores.where((s) => s['is_featured'] == true).toList();
        _isLoading = false;
      });
    } else {
      // Use demo data
      setState(() {
        _stores = _demoStores;
        _featuredStores = _demoStores.where((s) => s['is_featured'] == true).toList();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredStores {
    if (_searchQuery.isEmpty) return _stores;
    return _stores.where((store) {
      final name = (store['name'] ?? '').toLowerCase();
      final address = (store['address'] ?? '').toLowerCase();
      final city = (store['city'] ?? '').toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || address.contains(query) || city.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Select Store',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                // Search bar
                _buildSearchBar(),

                // Store list
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadStores,
                    color: AppColors.primary,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Featured stores
                          if (_featuredStores.isNotEmpty && _searchQuery.isEmpty) ...[
                            _buildSectionTitle('Featured Stores', Icons.star_rounded),
                            const SizedBox(height: 12),
                            _buildFeaturedStores(),
                            const SizedBox(height: 28),
                          ],

                          // Nearby / All stores
                          _buildSectionTitle(
                            _searchQuery.isEmpty ? 'Nearby Stores' : 'Search Results',
                            _searchQuery.isEmpty ? Icons.location_on_rounded : Icons.search_rounded,
                          ),
                          const SizedBox(height: 12),
                          ..._filteredStores.map((store) => _buildStoreCard(store)),
                          
                          if (_filteredStores.isEmpty)
                            _buildEmptyState(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.glassBorder.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                style: TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search stores...',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
            if (_searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _searchQuery = ''),
                child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedStores() {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _featuredStores.length,
        itemBuilder: (context, index) {
          final store = _featuredStores[index];
          return _buildFeaturedStoreCard(store, index);
        },
      ),
    );
  }

  Widget _buildFeaturedStoreCard(Map<String, dynamic> store, int index) {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value * (index.isEven ? 0.5 : -0.5)),
          child: GestureDetector(
            onTap: () => _selectStore(store),
            child: Container(
              width: 200,
              margin: EdgeInsets.only(right: 14, left: index == 0 ? 0 : 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.2),
                    AppColors.gradientPurple.withValues(alpha: 0.2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star_rounded, color: AppColors.primary, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Featured',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store['name'],
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, 
                              color: AppColors.textSecondary, size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              store['address'] ?? 'Address',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

  Widget _buildStoreCard(Map<String, dynamic> store) {
    final isSelected = _selectedStoreId == store['id'];
    final distance = store['distance_km'];

    return GestureDetector(
      onTap: () => _selectStore(store),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.glassBorder.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Store icon
            Container(
              width: 54,
              height: 54,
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
                Icons.storefront_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),

            const SizedBox(width: 14),

            // Store info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store['name'],
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    store['address'] ?? 'No address',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  if (distance != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.near_me_rounded,
                            color: AppColors.primary, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${distance.toStringAsFixed(1)} km away',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Selection indicator
            if (isSelected)
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(
              Icons.store_mall_directory_outlined,
              color: AppColors.textMuted,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'No stores found',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectStore(Map<String, dynamic> store) {
    HapticFeedback.selectionClick();
    setState(() => _selectedStoreId = store['id']);
    
    widget.onStoreSelected?.call(store);
    
    // Pop back with selection
    Future.delayed(const Duration(milliseconds: 200), () {
      Navigator.pop(context, store);
    });
  }
}
