// ============================================================
// store_orders_screen.dart - Store Order Management (Live API)
// ============================================================
// Store owner can:
// - View incoming orders (real-time from API)
// - Accept pending orders
// - Complete accepted orders
// - Reject orders
// - Filter by status
// ============================================================

import 'package:flutter/material.dart';
import '../../../services/api_service.dart';

class StoreOrdersScreen extends StatefulWidget {
  const StoreOrdersScreen({super.key});
  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  List<Map<String, dynamic>> _orders = [];
  int _total = 0;
  bool _loading = true;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    final filter = _filterStatus == 'all' ? null : _filterStatus;
    final result = await ApiService.getStoreOrders(statusFilter: filter);
    setState(() {
      _orders = List<Map<String, dynamic>>.from(result['orders'] ?? []);
      _total = result['total'] ?? 0;
      _loading = false;
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return const Color(0xFFFF9800);
      case 'accepted': return const Color(0xFF2196F3);
      case 'completed': return const Color(0xFF4CAF50);
      case 'cancelled': return const Color(0xFFF44336);
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending': return Icons.hourglass_top;
      case 'accepted': return Icons.thumb_up;
      case 'completed': return Icons.check_circle;
      case 'cancelled': return Icons.cancel;
      default: return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadOrders,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSummaryCards(),
              const SizedBox(height: 20),
              _buildFilters(),
              const SizedBox(height: 16),
              _buildOrdersList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFFF9800)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.receipt_long, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Orders', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              Text('$_total total orders', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final pending = _orders.where((o) => o['status'] == 'pending').length;
    final accepted = _orders.where((o) => o['status'] == 'accepted').length;
    final completed = _orders.where((o) => o['status'] == 'completed').length;
    final totalRev = _orders.fold<double>(0.0, (sum, o) => sum + ((o['total_amount'] ?? 0) as num).toDouble());

    return Row(
      children: [
        _buildStatCard('Pending', '$pending', const Color(0xFFFF9800), Icons.hourglass_top),
        const SizedBox(width: 8),
        _buildStatCard('Active', '$accepted', const Color(0xFF2196F3), Icons.thumb_up),
        const SizedBox(width: 8),
        _buildStatCard('Done', '$completed', const Color(0xFF4CAF50), Icons.check_circle),
        const SizedBox(width: 8),
        _buildStatCard('Revenue', '\$${totalRev.toStringAsFixed(0)}', const Color(0xFF6C63FF), Icons.attach_money),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: color.withOpacity(0.8), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['all', 'pending', 'accepted', 'completed', 'cancelled'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = _filterStatus == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f[0].toUpperCase() + f.substring(1)),
              selected: selected,
              selectedColor: const Color(0xFF6C63FF),
              backgroundColor: const Color(0xFF1A1F36),
              labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70, fontSize: 13),
              onSelected: (_) {
                setState(() => _filterStatus = f);
                _loadOrders();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrdersList() {
    if (_loading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }
    if (_orders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F36),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(Icons.receipt_long, color: Colors.white.withOpacity(0.3), size: 48),
            const SizedBox(height: 12),
            Text('No orders found', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16)),
          ],
        ),
      );
    }

    return Column(
      children: _orders.map((order) => _buildOrderItem(order)).toList(),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    final status = order['status'] ?? 'unknown';
    final color = _getStatusColor(status);
    final amount = ((order['total_amount'] ?? 0) as num).toDouble();
    final orderNum = order['order_number'] ?? 'N/A';
    final createdAt = order['created_at'] ?? '';
    final itemCount = order['item_count'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_getStatusIcon(status), color: color, size: 24),
            ),
            title: Text(orderNum, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('$itemCount items • ${createdAt.split('T').first}',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                Text(order['payment_method'] ?? 'N/A',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('\$${amount.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(status.toUpperCase(),
                      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          // Action buttons based on status
          if (status == 'pending' || status == 'accepted')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  if (status == 'pending') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _acceptOrder(order['id']),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Accept'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _rejectOrder(order['id']),
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                  if (status == 'accepted') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _completeOrder(order['id']),
                        icon: const Icon(Icons.done_all, size: 18),
                        label: const Text('Mark Complete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _acceptOrder(String orderId) async {
    final result = await ApiService.acceptOrder(orderId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Order accepted'),
          backgroundColor: (result['success'] == true) ? Colors.green : Colors.red,
        ),
      );
      _loadOrders();
    }
  }

  Future<void> _completeOrder(String orderId) async {
    final result = await ApiService.completeOrder(orderId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Order completed'),
          backgroundColor: (result['success'] == true) ? Colors.green : Colors.red,
        ),
      );
      _loadOrders();
    }
  }

  Future<void> _rejectOrder(String orderId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text('Reject Order?', style: TextStyle(color: Colors.white)),
        content: Text('This cannot be undone.', style: TextStyle(color: Colors.white.withOpacity(0.7))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await ApiService.rejectOrder(orderId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Order rejected'), backgroundColor: Colors.orange),
        );
        _loadOrders();
      }
    }
  }
}
