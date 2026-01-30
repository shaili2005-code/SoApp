// ============================================================
// store_orders_screen.dart - Transaction History
// ============================================================
// Traditional retail store: Customer scans → Pays → Leaves
// Transactions are instant - no approval workflow needed
// ============================================================

import 'package:flutter/material.dart';

class StoreOrdersScreen extends StatefulWidget {
  const StoreOrdersScreen({super.key});

  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  static const Color primaryColor = Color(0xFFF59E0B);
  
  String _selectedFilter = 'Today';
  
  // Mock transactions - In-store purchases (scan → pay → done)
  final List<Map<String, dynamic>> _transactions = [
    {
      'id': 'TXN-001',
      'customer': 'Walk-in Customer',
      'items': 3,
      'amount': 450.0,
      'paymentMethod': 'UPI',
      'time': '11:30 AM',
      'date': 'Today',
      'products': ['Milk ×2', 'Bread', 'Eggs'],
    },
    {
      'id': 'TXN-002',
      'customer': 'Priya Patel',
      'items': 5,
      'amount': 890.0,
      'paymentMethod': 'Card',
      'time': '11:05 AM',
      'date': 'Today',
      'products': ['Rice (5kg)', 'Cooking Oil', 'Spices', 'Lentils', 'Sugar'],
    },
    {
      'id': 'TXN-003',
      'customer': 'Walk-in Customer',
      'items': 2,
      'amount': 320.0,
      'paymentMethod': 'Cash',
      'time': '10:30 AM',
      'date': 'Today',
      'products': ['Chicken (1kg)', 'Vegetables'],
    },
    {
      'id': 'TXN-004',
      'customer': 'Amit Kumar',
      'items': 7,
      'amount': 1250.0,
      'paymentMethod': 'UPI',
      'time': '09:15 AM',
      'date': 'Today',
      'products': ['Fruits', 'Yogurt', 'Juice', 'Snacks', 'Cheese', 'Butter', 'Cream'],
    },
    {
      'id': 'TXN-005',
      'customer': 'Walk-in Customer',
      'items': 4,
      'amount': 680.0,
      'paymentMethod': 'Card',
      'time': '08:45 PM',
      'date': 'Yesterday',
      'products': ['Detergent', 'Soap', 'Shampoo', 'Toothpaste'],
    },
    {
      'id': 'TXN-006',
      'customer': 'Rahul Sharma',
      'items': 2,
      'amount': 199.0,
      'paymentMethod': 'UPI',
      'time': '06:30 PM',
      'date': 'Yesterday',
      'products': ['Biscuits', 'Cold Drinks'],
    },
  ];

  final List<String> _filters = ['Today', 'Yesterday', 'This Week', 'This Month'];

  List<Map<String, dynamic>> get _filteredTransactions {
    if (_selectedFilter == 'Today') {
      return _transactions.where((t) => t['date'] == 'Today').toList();
    } else if (_selectedFilter == 'Yesterday') {
      return _transactions.where((t) => t['date'] == 'Yesterday').toList();
    }
    return _transactions; // All for week/month
  }

  double get _totalRevenue {
    return _filteredTransactions.fold(0.0, (sum, t) => sum + (t['amount'] as double));
  }

  Color _getPaymentColor(String method) {
    switch (method) {
      case 'UPI':
        return const Color(0xFF6366F1);
      case 'Card':
        return const Color(0xFF22C55E);
      case 'Cash':
        return primaryColor;
      default:
        return Colors.grey;
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'UPI':
        return Icons.qr_code_rounded;
      case 'Card':
        return Icons.credit_card_rounded;
      case 'Cash':
        return Icons.payments_rounded;
      default:
        return Icons.payment_rounded;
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
          _buildSummaryCards(),
          const SizedBox(height: 24),
          _buildFilterTabs(),
          const SizedBox(height: 24),
          _buildTransactionsList(),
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
              'Transactions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'In-store purchase history',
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

  Widget _buildSummaryCards() {
    final todayTransactions = _transactions.where((t) => t['date'] == 'Today').length;
    final todayRevenue = _transactions
        .where((t) => t['date'] == 'Today')
        .fold(0.0, (sum, t) => sum + (t['amount'] as double));

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Today\'s Sales',
            '₹${todayRevenue.toStringAsFixed(0)}',
            '+₹450 from yesterday',
            Icons.trending_up_rounded,
            const Color(0xFF22C55E),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Transactions',
            '$todayTransactions',
            'Completed today',
            Icons.receipt_long_rounded,
            const Color(0xFF6366F1),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Avg. Basket',
            '₹${(todayRevenue / todayTransactions).toStringAsFixed(0)}',
            'Per customer',
            Icons.shopping_basket_rounded,
            primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Row(
      children: [
        Text(
          'Filter by: ',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
        const SizedBox(width: 12),
        ..._filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _selectedFilter = filter),
                borderRadius: BorderRadius.circular(8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(colors: [primaryColor, const Color(0xFFFBBF24)])
                        : null,
                    color: isSelected ? null : const Color(0xFF1A1A35),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : const Color(0xFF252540),
                    ),
                  ),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        const Spacer(),
        Text(
          'Total: ₹${_totalRevenue.toStringAsFixed(0)}',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList() {
    if (_filteredTransactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(60),
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 64, color: Colors.white.withValues(alpha: 0.3)),
              const SizedBox(height: 16),
              Text(
                'No transactions found',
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
        children: _filteredTransactions.asMap().entries.map((entry) {
          final index = entry.key;
          final txn = entry.value;
          return Column(
            children: [
              _buildTransactionItem(txn),
              if (index < _filteredTransactions.length - 1)
                const Divider(color: Color(0xFF252540), height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> txn) {
    final paymentColor = _getPaymentColor(txn['paymentMethod']);
    final paymentIcon = _getPaymentIcon(txn['paymentMethod']);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showTransactionDetails(txn),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Payment method icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: paymentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(paymentIcon, color: paymentColor, size: 22),
              ),
              const SizedBox(width: 14),
              // Transaction details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          txn['id'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 10),
                              const SizedBox(width: 4),
                              const Text(
                                'Paid',
                                style: TextStyle(
                                  color: Color(0xFF22C55E),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person_outline, 
                             color: Colors.white.withValues(alpha: 0.4), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          txn['customer'],
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.shopping_bag_outlined, 
                             color: Colors.white.withValues(alpha: 0.4), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${txn['items']} items',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Amount and time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${txn['amount'].toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: paymentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          txn['paymentMethod'],
                          style: TextStyle(
                            color: paymentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        txn['time'],
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(Map<String, dynamic> txn) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.receipt_rounded, color: primaryColor),
                const SizedBox(width: 10),
                Text(txn['id'], style: const TextStyle(color: Colors.white)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Paid',
                    style: TextStyle(
                      color: Color(0xFF22C55E),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
              _detailRow('Customer', txn['customer']),
              _detailRow('Time', '${txn['time']} • ${txn['date']}'),
              _detailRow('Payment', txn['paymentMethod']),
              _detailRow('Total', '₹${txn['amount'].toStringAsFixed(0)}'),
              const SizedBox(height: 16),
              Text(
                'Items Purchased (${txn['items']})',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (txn['products'] as List<String>).map((product) {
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
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Receipt sent to printer'),
                  backgroundColor: primaryColor,
                ),
              );
            },
            icon: const Icon(Icons.print_rounded, size: 16),
            label: const Text('Print Receipt'),
            style: TextButton.styleFrom(foregroundColor: primaryColor),
          ),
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
}
