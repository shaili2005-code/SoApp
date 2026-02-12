// ============================================================
// stores_screen.dart - Store Management
// ============================================================
// Features:
// - Store list with status filtering
// - Approve/reject pending stores
// - View store details
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/utils/theme.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All Status';

  // Demo stores data
  final List<Map<String, dynamic>> _stores = [
    {
      'name': 'Dmart',
      'email': 'dmart@store.com',
      'phone': '9876543210',
      'address': 'Mumbai, India',
      'status': 'approved',
      'products': 45,
      'orders': 26,
      'revenue': 7955.0,
      'color': Color(0xFF22C55E),
    },
    {
      'name': 'BigBazaar',
      'email': 'bigbazaar@store.com',
      'phone': '9876543211',
      'address': 'Delhi, India',
      'status': 'approved',
      'products': 32,
      'orders': 12,
      'revenue': 3200.0,
      'color': Color(0xFF6366F1),
    },
    {
      'name': 'Reliance Fresh',
      'email': 'reliance@store.com',
      'phone': '9876543212',
      'address': 'Bangalore, India',
      'status': 'pending',
      'products': 0,
      'orders': 0,
      'revenue': 0.0,
      'color': Color(0xFFF59E0B),
    },
  ];

  List<Map<String, dynamic>> get _filteredStores {
    return _stores.where((store) {
      final matchesSearch = store['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          store['email'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'All Status' || store['status'] == _statusFilter.toLowerCase();
      return matchesSearch && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(),
          
          const SizedBox(height: 24),
          
          // Search and Filter
          _buildSearchBar(),
          
          const SizedBox(height: 24),
          
          // Stores Grid
          Expanded(
            child: _buildStoresGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final approvedCount = _stores.where((s) => s['status'] == 'approved').length;
    final pendingCount = _stores.where((s) => s['status'] == 'pending').length;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Manage Stores',
              style: AppTextStyles.heading.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 4),
            Text(
              'View, approve and manage all stores',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$approvedCount Approved',
                style: const TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$pendingCount Pending',
                style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    style: TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search stores...',
                      hintStyle: TextStyle(color: AppColors.textMuted),
                      border: InputBorder.none,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _statusFilter,
              dropdownColor: AppColors.surface,
              style: TextStyle(color: AppColors.textPrimary),
              icon: Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
              items: ['All Status', 'Approved', 'Pending', 'Rejected'].map((status) {
                return DropdownMenuItem(value: status, child: Text(status));
              }).toList(),
              onChanged: (v) => setState(() => _statusFilter = v!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStoresGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.0,
          ),
          itemCount: _filteredStores.length,
          itemBuilder: (context, index) => _buildStoreCard(_filteredStores[index]),
        );
      },
    );
  }

  Widget _buildStoreCard(Map<String, dynamic> store) {
    final isApproved = store['status'] == 'approved';
    final isPending = store['status'] == 'pending';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (store['color'] as Color).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.storefront_rounded,
                  color: store['color'] as Color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store['name'],
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      store['address'],
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isApproved ? const Color(0xFF22C55E) : const Color(0xFFF59E0B)).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  store['status'].toString().toUpperCase(),
                  style: TextStyle(
                    color: isApproved ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Contact info
          _buildInfoRow(Icons.email_outlined, store['email']),
          const SizedBox(height: 6),
          _buildInfoRow(Icons.phone_outlined, store['phone']),
          
          const Spacer(),
          
          // Stats row
          if (isApproved) ...[
            Row(
              children: [
                _buildMiniStat('Products', store['products'].toString()),
                _buildMiniStat('Orders', store['orders'].toString()),
                _buildMiniStat('Revenue', '₹${store['revenue'].toStringAsFixed(0)}'),
              ],
            ),
            const SizedBox(height: 16),
          ],
          
          // Action buttons
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: _buildActionButton('Approve', const Color(0xFF22C55E), Icons.check),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton('Reject', const Color(0xFFEF4444), Icons.close),
                ),
              ],
            )
          else
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => HapticFeedback.lightImpact(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.visibility_outlined, color: AppColors.textSecondary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'View Details',
                        style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, IconData icon) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => HapticFeedback.lightImpact(),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
