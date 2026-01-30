// ============================================================
// store_overview_screen.dart - Store Dashboard Overview
// ============================================================
// Features:
// - Stats cards with today's metrics
// - Quick action buttons
// - Recent orders list
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StoreOverviewScreen extends StatefulWidget {
  const StoreOverviewScreen({super.key});

  @override
  State<StoreOverviewScreen> createState() => _StoreOverviewScreenState();
}

class _StoreOverviewScreenState extends State<StoreOverviewScreen> {
  // Store theme colors
  static const Color primaryColor = Color(0xFFF59E0B);
  static const Color primaryLight = Color(0xFFFBBF24);
  
  // Mock data
  final int _todayOrders = 5;
  final double _todayRevenue = 2450.0;
  final int _totalProducts = 24;
  final int _pendingRfid = 2;

  final List<Map<String, dynamic>> _recentOrders = [
    {'id': 'ORD-001', 'customer': 'Rahul Sharma', 'amount': 450.0, 'status': 'Pending', 'time': '10 min ago'},
    {'id': 'ORD-002', 'customer': 'Priya Patel', 'amount': 890.0, 'status': 'Processing', 'time': '25 min ago'},
    {'id': 'ORD-003', 'customer': 'Amit Kumar', 'amount': 320.0, 'status': 'Completed', 'time': '1 hour ago'},
    {'id': 'ORD-004', 'customer': 'Sneha Reddy', 'amount': 1250.0, 'status': 'Completed', 'time': '2 hours ago'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildStatsGrid(),
          const SizedBox(height: 32),
          _buildQuickActions(),
          const SizedBox(height: 32),
          _buildRecentOrders(),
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
              'Store Overview',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Here's what's happening with your store today.",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                'Last updated',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
              ),
              const SizedBox(width: 8),
              const Text(
                'Just now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      _StatData(
        title: "Today's Orders",
        value: _todayOrders.toString(),
        subtitle: '+2 from yesterday',
        icon: Icons.shopping_bag_rounded,
        color: const Color(0xFF6366F1),
        gradient: [const Color(0xFF6366F1), const Color(0xFF818CF8)],
      ),
      _StatData(
        title: "Today's Revenue",
        value: '₹${_todayRevenue.toStringAsFixed(0)}',
        subtitle: '+₹450 from yesterday',
        icon: Icons.currency_rupee_rounded,
        color: const Color(0xFF22C55E),
        gradient: [const Color(0xFF22C55E), const Color(0xFF4ADE80)],
      ),
      _StatData(
        title: 'Total Products',
        value: _totalProducts.toString(),
        subtitle: 'In inventory',
        icon: Icons.inventory_2_rounded,
        color: primaryColor,
        gradient: [primaryColor, primaryLight],
      ),
      _StatData(
        title: 'Pending RFID',
        value: _pendingRfid.toString(),
        subtitle: 'Awaiting approval',
        icon: Icons.nfc_rounded,
        color: const Color(0xFF8B5CF6),
        gradient: [const Color(0xFF8B5CF6), const Color(0xFFA855F7)],
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1000 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.8,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) => _buildStatCard(stats[index]),
        );
      },
    );
  }

  Widget _buildStatCard(_StatData stat) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: stat.color.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: stat.color.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  stat.title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stat.value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stat.subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: stat.gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(stat.icon, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(
        title: 'Add\nProduct',
        subtitle: 'New item',
        icon: Icons.add_box_rounded,
        color: const Color(0xFF22C55E),
      ),
      _QuickAction(
        title: 'View\nOrders',
        subtitle: '5 pending',
        icon: Icons.receipt_long_rounded,
        color: const Color(0xFF6366F1),
      ),
      _QuickAction(
        title: 'Request\nRFID Tags',
        subtitle: '2 pending',
        icon: Icons.nfc_rounded,
        color: const Color(0xFF8B5CF6),
      ),
      _QuickAction(
        title: 'Update\nProfile',
        subtitle: 'Store info',
        icon: Icons.store_rounded,
        color: primaryColor,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 2.2,
              ),
              itemCount: actions.length,
              itemBuilder: (context, index) => _buildQuickActionCard(actions[index]),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(_QuickAction action) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => HapticFeedback.lightImpact(),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF252540),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(action.icon, color: action.color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      action.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      action.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: action.color,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Orders',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: TextStyle(color: primaryColor, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF252540)),
          ),
          child: Column(
            children: _recentOrders.asMap().entries.map((entry) {
              final index = entry.key;
              final order = entry.value;
              return Column(
                children: [
                  _buildOrderItem(order),
                  if (index < _recentOrders.length - 1)
                    Divider(color: const Color(0xFF252540), height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    Color statusColor;
    switch (order['status']) {
      case 'Pending':
        statusColor = const Color(0xFFF59E0B);
        break;
      case 'Processing':
        statusColor = const Color(0xFF6366F1);
        break;
      case 'Completed':
        statusColor = const Color(0xFF22C55E);
        break;
      default:
        statusColor = Colors.grey;
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              color: primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      order['id'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        order['status'],
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  order['customer'],
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${order['amount'].toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                order['time'],
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<Color> gradient;

  _StatData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.gradient,
  });
}

class _QuickAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  _QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
