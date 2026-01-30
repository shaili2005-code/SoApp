// ============================================================
// store_orders_screen.dart - Order Management
// ============================================================
// Features:
// - Order listing with status filters
// - Order details view
// - Update order status
// ============================================================

import 'package:flutter/material.dart';

class StoreOrdersScreen extends StatefulWidget {
  const StoreOrdersScreen({super.key});

  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  static const Color primaryColor = Color(0xFFF59E0B);
  
  String _selectedStatus = 'All';
  
  // Mock orders
  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'ORD-001',
      'customer': 'Rahul Sharma',
      'email': 'rahul@email.com',
      'items': 3,
      'amount': 450.0,
      'status': 'Pending',
      'date': '30 Jan 2026, 11:30 AM',
      'products': ['Milk', 'Bread', 'Eggs'],
    },
    {
      'id': 'ORD-002',
      'customer': 'Priya Patel',
      'email': 'priya@email.com',
      'items': 5,
      'amount': 890.0,
      'status': 'Processing',
      'date': '30 Jan 2026, 11:05 AM',
      'products': ['Rice', 'Oil', 'Spices', 'Lentils', 'Sugar'],
    },
    {
      'id': 'ORD-003',
      'customer': 'Amit Kumar',
      'email': 'amit@email.com',
      'items': 2,
      'amount': 320.0,
      'status': 'Completed',
      'date': '30 Jan 2026, 10:30 AM',
      'products': ['Chicken', 'Vegetables'],
    },
    {
      'id': 'ORD-004',
      'customer': 'Sneha Reddy',
      'email': 'sneha@email.com',
      'items': 7,
      'amount': 1250.0,
      'status': 'Completed',
      'date': '30 Jan 2026, 09:15 AM',
      'products': ['Fruits', 'Yogurt', 'Juice', 'Snacks', 'Cheese', 'Butter', 'Cream'],
    },
    {
      'id': 'ORD-005',
      'customer': 'Vikram Singh',
      'email': 'vikram@email.com',
      'items': 4,
      'amount': 680.0,
      'status': 'Pending',
      'date': '29 Jan 2026, 08:45 PM',
      'products': ['Fish', 'Prawns', 'Lemon', 'Herbs'],
    },
  ];

  final List<String> _statusFilters = ['All', 'Pending', 'Processing', 'Completed', 'Cancelled'];

  List<Map<String, dynamic>> get _filteredOrders {
    if (_selectedStatus == 'All') return _orders;
    return _orders.where((o) => o['status'] == _selectedStatus).toList();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return const Color(0xFFF59E0B);
      case 'Processing':
        return const Color(0xFF6366F1);
      case 'Completed':
        return const Color(0xFF22C55E);
      case 'Cancelled':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildStatusTabs(),
          const SizedBox(height: 24),
          _buildOrdersTable(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final pendingCount = _orders.where((o) => o['status'] == 'Pending').length;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Orders',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_orders.length} total orders • $pendingCount pending',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A35),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF252540)),
              ),
              child: Row(
                children: [
                  Icon(Icons.download_rounded, color: primaryColor, size: 18),
                  const SizedBox(width: 8),
                  const Text('Export', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _statusFilters.map((status) {
          final isSelected = _selectedStatus == status;
          final count = status == 'All' 
              ? _orders.length 
              : _orders.where((o) => o['status'] == status).length;
          
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _selectedStatus = status),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(colors: [primaryColor, const Color(0xFFFBBF24)])
                        : null,
                    color: isSelected ? null : const Color(0xFF1A1A35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : const Color(0xFF252540),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        status,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(width: 8),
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
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
                            fontSize: 11,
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

  Widget _buildOrdersTable() {
    if (_filteredOrders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(60),
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 64, color: Colors.white.withValues(alpha: 0.3)),
              const SizedBox(height: 16),
              Text(
                'No orders found',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Column(
        children: [
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF252540).withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                _tableHeader('Order ID', flex: 2),
                _tableHeader('Customer', flex: 3),
                _tableHeader('Items', flex: 1),
                _tableHeader('Amount', flex: 2),
                _tableHeader('Status', flex: 2),
                _tableHeader('Date', flex: 2),
                _tableHeader('Actions', flex: 2),
              ],
            ),
          ),
          // Table rows
          ..._filteredOrders.map((order) => _buildOrderRow(order)).toList(),
        ],
      ),
    );
  }

  Widget _tableHeader(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.6),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOrderRow(Map<String, dynamic> order) {
    final statusColor = _getStatusColor(order['status']);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFF252540).withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          // Order ID
          Expanded(
            flex: 2,
            child: Text(
              order['id'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Customer
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order['customer'],
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  order['email'],
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Items
          Expanded(
            flex: 1,
            child: Text(
              '${order['items']}',
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          // Amount
          Expanded(
            flex: 2,
            child: Text(
              '₹${order['amount'].toStringAsFixed(0)}',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Status
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                order['status'],
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Date
          Expanded(
            flex: 2,
            child: Text(
              order['date'],
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ),
          // Actions
          Expanded(
            flex: 2,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _showOrderDetails(order),
                  icon: Icon(Icons.visibility_outlined, color: primaryColor, size: 18),
                  tooltip: 'View Details',
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                const SizedBox(width: 4),
                if (order['status'] == 'Pending')
                  IconButton(
                    onPressed: () => _updateOrderStatus(order, 'Processing'),
                    icon: const Icon(Icons.check_circle_outline, color: Color(0xFF22C55E), size: 18),
                    tooltip: 'Accept Order',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(8),
                  ),
                if (order['status'] == 'Processing')
                  IconButton(
                    onPressed: () => _updateOrderStatus(order, 'Completed'),
                    icon: const Icon(Icons.done_all_rounded, color: Color(0xFF22C55E), size: 18),
                    tooltip: 'Mark Complete',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(8),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Order ${order['id']}', style: const TextStyle(color: Colors.white)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(order['status']).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                order['status'],
                style: TextStyle(
                  color: _getStatusColor(order['status']),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Customer', order['customer']),
              _detailRow('Email', order['email']),
              _detailRow('Date', order['date']),
              _detailRow('Total Amount', '₹${order['amount'].toStringAsFixed(0)}'),
              const SizedBox(height: 16),
              Text(
                'Products (${order['items']} items)',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (order['products'] as List<String>).map((product) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF252540),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(product, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white70)),
          ),
        ],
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

  void _updateOrderStatus(Map<String, dynamic> order, String newStatus) {
    setState(() {
      order['status'] = newStatus;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order ${order['id']} marked as $newStatus'),
        backgroundColor: primaryColor,
      ),
    );
  }
}
