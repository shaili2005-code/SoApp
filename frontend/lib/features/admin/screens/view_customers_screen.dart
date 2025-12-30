// ============================================================
// view_customers_screen.dart - Professional Table View
// ============================================================
// Clean table layout with:
// - All important customer info visible in columns
// - Eye icon button for viewing full details
// - Block/Activate actions in each row
// - Smooth scrolling with fixed header
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';

class ViewCustomersScreen extends StatefulWidget {
  const ViewCustomersScreen({super.key});

  @override
  State<ViewCustomersScreen> createState() => _ViewCustomersScreenState();
}

class _ViewCustomersScreenState extends State<ViewCustomersScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _customers = [];
  int _totalCount = 0;
  String _statusFilter = 'all';
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _loadCustomers();
    });
  }

  Future<void> _loadCustomers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getAdminCustomers(
        statusFilter: _statusFilter == 'all' ? null : _statusFilter,
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );
      
      if (result['success'] && mounted) {
        final list = result['customers'] as List? ?? [];
        setState(() {
          _customers = list.map((c) => c as Map<String, dynamic>).toList();
          _totalCount = result['total'] ?? list.length;
        });
      }
    } catch (e) {
      debugPrint('Error loading customers: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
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
          const SizedBox(height: 20),
          _buildSearchFilter(),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF00D4AA), strokeWidth: 2))
                : _customers.isEmpty
                    ? _buildEmptyState()
                    : _buildCustomerTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final activeCount = _customers.where((c) => c['is_active'] == true).length;
    final blockedCount = _customers.where((c) => c['is_active'] == false).length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF00D4AA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer Management', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                Text('View and manage all registered customers', style: TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ],
        ),
        Row(
          children: [
            _statBadge('$activeCount Active', const Color(0xFF22C55E)),
            const SizedBox(width: 10),
            _statBadge('$blockedCount Blocked', const Color(0xFFEF4444)),
            const SizedBox(width: 10),
            _statBadge('$_totalCount Total', const Color(0xFF3B82F6)),
          ],
        ),
      ],
    );
  }

  Widget _statBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }

  Widget _buildSearchFilter() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Search by name, email or phone...',
                hintStyle: TextStyle(color: Colors.white38),
                prefixIcon: Icon(Icons.search, color: Color(0xFF00D4AA), size: 20),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _statusFilter,
              dropdownColor: const Color(0xFF252540),
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF00D4AA), size: 20),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Status')),
                DropdownMenuItem(value: 'active', child: Text('Active Only')),
                DropdownMenuItem(value: 'inactive', child: Text('Blocked Only')),
              ],
              onChanged: (value) {
                setState(() => _statusFilter = value ?? 'all');
                _loadCustomers();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, color: Colors.white24, size: 60),
          SizedBox(height: 16),
          Text('No customers found', style: TextStyle(color: Colors.white54, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildCustomerTable() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFF252540),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 50, child: Text('#', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const Expanded(flex: 2, child: Text('CUSTOMER', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const Expanded(flex: 2, child: Text('EMAIL', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const Expanded(child: Text('PHONE', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const SizedBox(width: 80, child: Text('WALLET', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const SizedBox(width: 60, child: Text('ORDERS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const SizedBox(width: 80, child: Text('STATUS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                const SizedBox(width: 100, child: Text('ACTIONS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.center)),
              ],
            ),
          ),
          // Table Body
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: _customers.length,
              itemBuilder: (context, index) => _buildCustomerRow(index, _customers[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerRow(int index, Map<String, dynamic> customer) {
    final name = customer['full_name'] ?? 'Unknown';
    final email = customer['email'] ?? '-';
    final phone = customer['phone'] ?? '-';
    final isActive = customer['is_active'] ?? true;
    final wallet = (customer['wallet_balance'] ?? 0).toStringAsFixed(0);
    final orders = customer['order_count'] ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          // Index
          SizedBox(width: 50, child: Text('${index + 1}', style: const TextStyle(color: Colors.white38, fontSize: 13))),
          
          // Customer Name with Avatar
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF00D4AA).withValues(alpha: 0.2) : const Color(0xFFEF4444).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(name[0].toUpperCase(), style: TextStyle(color: isActive ? const Color(0xFF00D4AA) : const Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13), overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
          
          // Email
          Expanded(flex: 2, child: Text(email, style: const TextStyle(color: Colors.white60, fontSize: 13), overflow: TextOverflow.ellipsis)),
          
          // Phone
          Expanded(child: Text(phone, style: const TextStyle(color: Colors.white60, fontSize: 13), overflow: TextOverflow.ellipsis)),
          
          // Wallet
          SizedBox(width: 80, child: Text('₹$wallet', style: const TextStyle(color: Color(0xFF00D4AA), fontWeight: FontWeight.w600, fontSize: 13))),
          
          // Orders
          SizedBox(width: 60, child: Text('$orders', style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w600, fontSize: 13))),
          
          // Status Badge
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444)).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isActive ? 'Active' : 'Blocked',
                style: TextStyle(color: isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444), fontSize: 11, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          // Actions
          SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // View Details Button
                Tooltip(
                  message: 'View Details',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showCustomerDetails(customer),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.visibility_outlined, color: Color(0xFF3B82F6), size: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Block/Activate Button
                Tooltip(
                  message: isActive ? 'Block Customer' : 'Activate Customer',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _toggleCustomerStatus(customer),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: (isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E)).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(isActive ? Icons.block : Icons.check_circle_outline, color: isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E), size: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  void _showCustomerDetails(Map<String, dynamic> customer) {
    final name = customer['full_name'] ?? 'Unknown';
    final email = customer['email'] ?? 'N/A';
    final phone = customer['phone'] ?? 'N/A';
    final isActive = customer['is_active'] ?? true;
    final wallet = (customer['wallet_balance'] ?? 0).toStringAsFixed(2);
    final orders = customer['order_count'] ?? 0;
    final createdAt = customer['created_at'] ?? '';
    final id = customer['id'] ?? '';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFF00D4AA) : const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444)).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(isActive ? 'Active Customer' : 'Blocked', style: TextStyle(color: isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444), fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.white54, size: 20)),
                ],
              ),
              const SizedBox(height: 24),
              // Details Grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF252540),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _detailRow('Email', email, Icons.email_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Phone', phone, Icons.phone_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Wallet Balance', '₹$wallet', Icons.account_balance_wallet_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Total Orders', '$orders orders', Icons.shopping_bag_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Member Since', _formatDate(createdAt), Icons.calendar_today_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Customer ID', id.toString().length > 8 ? '${id.toString().substring(0, 8)}...' : id.toString(), Icons.badge_outlined),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _toggleCustomerStatus(customer);
                      },
                      icon: Icon(isActive ? Icons.block : Icons.check_circle, size: 16),
                      label: Text(isActive ? 'Block Customer' : 'Activate'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
                        side: BorderSide(color: isActive ? const Color(0xFFEF4444) : const Color(0xFF22C55E)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Close', style: TextStyle(color: Colors.white)),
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

  Widget _detailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00D4AA), size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
        ),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> _toggleCustomerStatus(Map<String, dynamic> customer) async {
    final isActive = customer['is_active'] ?? true;
    final name = customer['full_name'] ?? 'Customer';
    final id = customer['id'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(isActive ? 'Block Customer?' : 'Activate Customer?', style: const TextStyle(color: Colors.white, fontSize: 18)),
        content: Text(
          isActive ? 'This will prevent "$name" from accessing their account.' : 'This will restore "$name"\'s account access.',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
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
      final result = await ApiService.toggleCustomerStatus(id);
      
      if (result['success'] && mounted) {
        setState(() {
          final index = _customers.indexWhere((c) => c['id'] == id);
          if (index != -1) {
            _customers[index]['is_active'] = result['customer']['is_active'];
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
}
