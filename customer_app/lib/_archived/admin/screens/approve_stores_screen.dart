// ============================================================
// approve_stores_screen.dart - Approve Store Applications
// ============================================================
// Screen for reviewing and approving pending store applications.
// Features category and region filters with empty state.
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';

class ApproveStoresScreen extends StatefulWidget {
  const ApproveStoresScreen({super.key});

  @override
  State<ApproveStoresScreen> createState() => _ApproveStoresScreenState();
}

class _ApproveStoresScreenState extends State<ApproveStoresScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _pendingStores = [];
  int _pendingCount = 0;
  String _categoryFilter = 'all';
  String _regionFilter = 'all';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['All Categories', 'Retail', 'Restaurant', 'Grocery', 'Other'];
  final List<String> _regions = ['All Regions', 'North', 'South', 'East', 'West'];

  @override
  void initState() {
    super.initState();
    _loadPendingStores();
  }

  Future<void> _loadPendingStores() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getAdminPendingStores(
        category: _categoryFilter == 'all' ? null : _categoryFilter.toLowerCase(),
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );
      
      if (result['success'] && mounted) {
        final list = result['stores'] as List? ?? [];
        setState(() {
          _pendingStores = list.map((s) => s as Map<String, dynamic>).toList();
          _pendingCount = result['pending_count'] ?? list.length;
        });
      }
    } catch (e) {
      debugPrint('Error loading pending stores: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _approveStore(String storeId) async {
    try {
      final result = await ApiService.approveStore(storeId);
      if (result['success']) {
        _loadPendingStores();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Store approved successfully'), backgroundColor: Color(0xFF22C55E)),
          );
        }
      }
    } catch (e) {
      debugPrint('Error approving store: $e');
    }
  }

  Future<void> _rejectStore(String storeId) async {
    try {
      final result = await ApiService.rejectStore(storeId);
      if (result['success']) {
        _loadPendingStores();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Store rejected'), backgroundColor: Colors.grey),
          );
        }
      }
    } catch (e) {
      debugPrint('Error rejecting store: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Approve Stores', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Review and approve new store applications', style: TextStyle(color: Colors.white54, fontSize: 14)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('$_pendingCount Pending', style: const TextStyle(color: Color(0xFFF97316), fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Search and Filters
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _loadPendingStores(),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search stores...',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon: Icon(Icons.search, color: Colors.white38, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Category Filter
              _filterDropdown(_categories, _categoryFilter == 'all' ? 'All Categories' : _categoryFilter, (val) {
                setState(() => _categoryFilter = val == 'All Categories' ? 'all' : val);
                _loadPendingStores();
              }),
              const SizedBox(width: 16),
              // Region Filter
              _filterDropdown(_regions, _regionFilter == 'all' ? 'All Regions' : _regionFilter, (val) {
                setState(() => _regionFilter = val == 'All Regions' ? 'all' : val);
                _loadPendingStores();
              }),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
                : _pendingStores.isEmpty
                    ? _buildEmptyState()
                    : _buildStoresList(),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown(List<String> items, String value, Function(String) onChanged) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: const Color(0xFF252540),
          style: const TextStyle(color: Colors.white70, fontSize: 14),
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.white54),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: (val) => onChanged(val ?? items.first),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(60),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF252540),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.store_outlined, color: Colors.white38, size: 40),
            ),
            const SizedBox(height: 24),
            const Text('No Pending Approvals', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('All store applications have been reviewed or there are no new applications.', style: TextStyle(color: Colors.white54, fontSize: 14), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF252540),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text('Note:', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('This section will automatically populate when stores\nsubmit applications through the store dashboard.', style: TextStyle(color: Colors.white38, fontSize: 12), textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoresList() {
    return ListView.separated(
      itemCount: _pendingStores.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) => _buildPendingStoreCard(_pendingStores[index]),
    );
  }

  Widget _buildPendingStoreCard(Map<String, dynamic> store) {
    final name = store['name'] ?? 'Unknown Store';
    final email = store['email'] ?? '';
    final phone = store['phone'] ?? '';
    final category = store['category'] ?? 'retail';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF97316).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF252540),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.store, color: Colors.white54, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF97316).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(category, style: const TextStyle(color: Color(0xFFF97316), fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.email_outlined, color: Colors.white38, size: 14),
                    const SizedBox(width: 6),
                    Text(email, style: TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(width: 20),
                    Icon(Icons.phone_outlined, color: Colors.white38, size: 14),
                    const SizedBox(width: 6),
                    Text(phone, style: TextStyle(color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              OutlinedButton(
                onPressed: () => _rejectStore(store['id']),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Reject', style: TextStyle(color: Colors.redAccent)),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => _approveStore(store['id']),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Approve', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
