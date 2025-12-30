// ============================================================
// customers_screen.dart - Customer Management
// ============================================================
// Features:
// - Customer cards grid
// - Search and status filtering
// - View customer details
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/utils/theme.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All Status';

  // Demo customer data
  final List<Map<String, dynamic>> _customers = [
    {
      'name': 'Villan',
      'initials': 'V',
      'email': 'kp4150703@gmail.com',
      'phone': '7708666526',
      'pincode': '600019',
      'wallet': 0.0,
      'orders': 0,
      'status': 'Active',
      'color': Color(0xFFFF6B6B),
    },
    {
      'name': 'Shefali Shukla',
      'initials': 'SS',
      'email': 'shailinis256@gmail.com',
      'phone': '9305650046',
      'pincode': '211006',
      'wallet': 0.0,
      'orders': 0,
      'status': 'Active',
      'color': Color(0xFF6366F1),
    },
    {
      'name': 'mim',
      'initials': 'M',
      'email': 'sha@gmail.com',
      'phone': '9766354424',
      'pincode': '333111',
      'wallet': 0.0,
      'orders': 0,
      'status': 'Active',
      'color': Color(0xFF2DD4BF),
    },
    {
      'name': 'srp',
      'initials': 'S',
      'email': 'xyz@gmail',
      'phone': '1234567890',
      'pincode': '564123',
      'wallet': 0.0,
      'orders': 0,
      'status': 'Active',
      'color': Color(0xFFF59E0B),
    },
    {
      'name': 'sagar',
      'initials': 'S',
      'email': 'sagarsharan44@gmail.com',
      'phone': '7232985976',
      'pincode': '600113',
      'wallet': 0.0,
      'orders': 0,
      'status': 'Active',
      'color': Color(0xFF8B5CF6),
    },
    {
      'name': 'Shubham Dash',
      'initials': 'SD',
      'email': 'abc@gmail.com',
      'phone': '7016912592',
      'pincode': '394220',
      'wallet': 0.0,
      'orders': 0,
      'status': 'Active',
      'color': Color(0xFFEC4899),
    },
  ];

  List<Map<String, dynamic>> get _filteredCustomers {
    return _customers.where((customer) {
      final matchesSearch = customer['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          customer['email'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'All Status' || customer['status'] == _statusFilter;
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
          
          // Customer Grid
          Expanded(
            child: _buildCustomerGrid(),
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
            Text(
              'View All Customers',
              style: AppTextStyles.heading.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 4),
            Text(
              'Monitor customer accounts and their order history',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF2DD4BF).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${_customers.length} Total',
            style: const TextStyle(
              color: Color(0xFF2DD4BF),
              fontWeight: FontWeight.w600,
            ),
          ),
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
                      hintText: 'Search customers...',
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
              items: ['All Status', 'Active', 'Inactive'].map((status) {
                return DropdownMenuItem(value: status, child: Text(status));
              }).toList(),
              onChanged: (v) => setState(() => _statusFilter = v!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1000 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: _filteredCustomers.length,
          itemBuilder: (context, index) => _buildCustomerCard(_filteredCustomers[index]),
        );
      },
    );
  }

  Widget _buildCustomerCard(Map<String, dynamic> customer) {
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
          // Header row
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (customer['color'] as Color).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    customer['initials'],
                    style: TextStyle(
                      color: customer['color'] as Color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  customer['name'],
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Active',
                  style: TextStyle(
                    color: Color(0xFF22C55E),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Contact info
          _buildInfoRow(Icons.email_outlined, customer['email']),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.phone_outlined, customer['phone']),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.location_on_outlined, customer['pincode']),
          
          const Spacer(),
          
          // Stats row
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '₹${customer['wallet'].toStringAsFixed(0)}',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text('Wallet', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: AppColors.glassBorder.withValues(alpha: 0.3),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      customer['orders'].toString(),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text('Orders', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // View Details Button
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
        Icon(icon, color: AppColors.textMuted, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
