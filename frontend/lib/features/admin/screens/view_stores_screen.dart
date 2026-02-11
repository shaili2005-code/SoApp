// ============================================================
// view_stores_screen.dart - Production-Level Store Management
// ============================================================
// Professional table view for managing stores with:
// - Performance metrics (Revenue, Orders, Products)
// - Store blocking/activation
// - Detailed store profile modal
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';

class ViewStoresScreen extends StatefulWidget {
  const ViewStoresScreen({super.key});

  @override
  State<ViewStoresScreen> createState() => _ViewStoresScreenState();
}

class _ViewStoresScreenState extends State<ViewStoresScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _stores = [];
  int _activeCount = 0;
  String _statusFilter = 'all'; // all, active, blocked
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  Future<void> _loadStores() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getAdminStores(
        statusFilter: 'approved', // We only want approved stores here
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );
      
      if (result['success'] && mounted) {
        final list = result['stores'] as List? ?? [];
        List<Map<String, dynamic>> processedList = list.map((s) => s as Map<String, dynamic>).toList();
        
        // Local filtering for active/blocked status
        if (_statusFilter != 'all') {
          final isActive = _statusFilter == 'active';
          processedList = processedList.where((s) => (s['is_active'] ?? true) == isActive).toList();
        }
        
        setState(() {
          _stores = processedList;
          _activeCount = list.where((s) => s['is_active'] == true).length;
        });
      }
    } catch (e) {
      debugPrint('Error loading stores: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  void _showStoreDetails(Map<String, dynamic> store) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getStoreColor(store['name']),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        (store['name'] ?? 'S')[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store['name'] ?? 'Unknown Store',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Code: ${store['code'] ?? '-'}',
                          style: TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (store['is_active'] ?? true) ? const Color(0xFF22C55E).withValues(alpha: 0.1) : const Color(0xFFEF4444).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (store['is_active'] ?? true) ? 'Active' : 'Blocked',
                      style: TextStyle(
                        color: (store['is_active'] ?? true) ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(color: Colors.white10),
              const SizedBox(height: 24),
              
              // Details Grid
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _detailItem(Icons.person, 'Owner', store['owner_name'] ?? 'N/A'),
                        const SizedBox(height: 16),
                        _detailItem(Icons.email, 'Email', store['email'] ?? 'N/A'),
                        const SizedBox(height: 16),
                        _detailItem(Icons.phone, 'Phone', store['phone'] ?? 'N/A'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _detailItem(Icons.location_on, 'Location', '${store['city'] ?? '-'}, ${store['zip_code'] ?? '-'}'),
                        const SizedBox(height: 16),
                        _detailItem(Icons.shopping_bag, 'Products', '${store['products_count'] ?? 0} listed'),
                        const SizedBox(height: 16),
                        _detailItem(Icons.receipt_long, 'Total Orders', '${store['orders_count'] ?? 0} orders'),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close', style: TextStyle(color: Colors.white54)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      // Optional: Navigate to full details page if needed
                    },
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Full Profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white30, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white30, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _toggleStoreStatus(Map<String, dynamic> store) async {
    final isActive = store['is_active'] ?? true;
    final name = store['name'] ?? 'Store';
    final id = store['id'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(isActive ? 'Block Store?' : 'Activate Store?', style: const TextStyle(color: Colors.white)),
        content: Text(
          isActive ? 'This will prevent "$name" from accessing their dashboard.' : 'This will restore "$name"\'s access.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E)),
            child: Text(isActive ? 'Block' : 'Activate', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final result = await ApiService.toggleStoreStatus(id);
      
      if (result['success'] && mounted) {
        setState(() {
          final index = _stores.indexWhere((s) => s['id'] == id);
          if (index != -1) {
            _stores[index]['is_active'] = result['store']['is_active'];
          }
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Status updated'),
            backgroundColor: isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update status'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0F0F23),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildActiveStats(),
          const SizedBox(height: 24),
          _buildSearchFilter(),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF00D4AA)))
                : _stores.isEmpty
                    ? _buildEmptyState()
                    : _buildStoresTable(),
          ),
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
              'Store Management',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Monitor performance and manage access for all approved stores',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () {}, // Navigate to add store if needed
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Store'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00D4AA),
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
  
  Widget _buildActiveStats() {
    final active = _stores.where((s) => s['is_active'] == true).length;
    final blocked = _stores.where((s) => s['is_active'] == false).length;
    final highRev = _stores.where((s) => (s['revenue'] ?? 0) > 50000).length;
    
    return Row(
      children: [
        Expanded(child: _statCard('Active Stores', '$active', Icons.store_mall_directory, const Color(0xFF22C55E))),
        const SizedBox(width: 16),
        Expanded(child: _statCard('Blocked Stores', '$blocked', Icons.block, const Color(0xFFEF4444))),
        const SizedBox(width: 16),
        Expanded(child: _statCard('Top Performers', '$highRev', Icons.trending_up, const Color(0xFF00D4AA))),
      ],
    );
  }
  
  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilter() {
    return Row(
      children: [
        // Search
        Expanded(
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadStores(),
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search stores by name, code or city...',
                hintStyle: TextStyle(color: Colors.white30, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Colors.white30, size: 18),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Filter Tabs
        Container(
          height: 42,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              _filterTab('All', 'all'),
              _filterTab('Active', 'active'),
              _filterTab('Blocked', 'blocked'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterTab(String label, String value) {
    final isSelected = _statusFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() => _statusFilter = value);
        _loadStores();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3B82F6) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white60,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildStoresTable() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              color: const Color(0xFF252540),
              child: Row(
                children: const [
                  Expanded(flex: 3, child: Text('STORE NAME', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('LOCATION', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('REVENUE', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('ORDERS', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text('STATUS', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                  SizedBox(width: 100, child: Text('ACTIONS', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                ],
              ),
            ),
            // Table Body
            Expanded(
              child: ListView.separated(
                itemCount: _stores.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: Colors.white.withValues(alpha: 0.05)),
                itemBuilder: (context, index) {
                  final store = _stores[index];
                  return _buildStoreRow(store);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreRow(Map<String, dynamic> store) {
    final isActive = store['is_active'] ?? true;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Store Name & Logo
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _getStoreColor(store['name']),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      (store['name'] ?? 'S')[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store['name'] ?? 'Unknown Store',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Code: ${store['code'] ?? '-'}',
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Location
          Expanded(
            flex: 2,
            child: Text(
              store['city'] ?? 'Unknown',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          
          // Revenue
          Expanded(
            flex: 2,
            child: Text(
              '₹${store['revenue'] ?? 0}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          
          // Orders
          Expanded(
            flex: 2,
            child: Text(
              '${store['orders_count'] ?? 0}',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          
          // Status
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isActive ? 'Active' : 'Blocked',
                  style: TextStyle(
                    color: isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Actions
          SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_red_eye_outlined, color: Colors.white60, size: 18),
                  onPressed: () => _showStoreDetails(store), // View Details
                  tooltip: 'View Details',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: Icon(
                    isActive ? Icons.block_outlined : Icons.check_circle_outline,
                    color: isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
                    size: 18
                  ),
                  onPressed: () => _toggleStoreStatus(store),
                  tooltip: isActive ? 'Block Store' : 'Activate Store',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getStoreColor(String? name) {
    if (name == null) return Colors.grey;
    final colors = [
      const Color(0xFF00D4AA),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    ];
    return colors[name.length % colors.length].withValues(alpha: 0.8);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.store_outlined, color: Color(0xFF3B82F6), size: 48),
          ),
          const SizedBox(height: 24),
          const Text('No stores found', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Try adjusting your search or filters.', style: TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      ),
    );
  }
}
