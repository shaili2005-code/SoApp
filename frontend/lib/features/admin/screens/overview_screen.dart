// ============================================================
// overview_screen.dart - Premium Dashboard Overview
// ============================================================
// Professional admin dashboard with:
// - Animated stats cards with hover effects
// - Working Quick Actions with navigation
// - Real-time activity feed
// - Premium glassmorphism design
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';

class OverviewScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  
  const OverviewScreen({super.key, this.onNavigate});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _activities = [];
  String _lastUpdated = 'Just now';
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _loadDashboardData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      // Load stats and activities in PARALLEL for faster loading
      final results = await Future.wait([
        ApiService.getAdminDashboardStats(),
        ApiService.getAdminActivities(),
      ]);
      
      final statsResult = results[0];
      final activitiesResult = results[1];
      
      if (mounted) {
        if (statsResult['success']) {
          setState(() {
            _stats = statsResult['data'] ?? {};
            _lastUpdated = 'Just now';
          });
        }
        
        if (activitiesResult['success']) {
          final list = activitiesResult['activities'] as List? ?? [];
          setState(() {
            _activities = list.map((a) => a as Map<String, dynamic>).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading dashboard: $e');
    }
    
    if (mounted) {
      setState(() => _isLoading = false);
      _animController.forward();
    }
  }

  void _navigateTo(int index) {
    if (widget.onNavigate != null) {
      widget.onNavigate!(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
            ),
            const SizedBox(height: 16),
            const Text('Loading dashboard...', style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: const Color(0xFF00D4AA),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildStatsCards(),
              const SizedBox(height: 32),
              _buildQuickActions(),
              const SizedBox(height: 32),
              _buildRecentActivities(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF00D4AA).withValues(alpha: 0.1), const Color(0xFF00B4D8).withValues(alpha: 0.05), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00D4AA).withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF00D4AA).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: const Icon(Icons.dashboard_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dashboard Overview', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  Text("Welcome back! Here's what's happening with SoApp today.", style: TextStyle(color: Colors.white54, fontSize: 14)),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.white38, size: 16),
                    const SizedBox(width: 8),
                    Text(_lastUpdated, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: Icon(icon, color: const Color(0xFF00D4AA), size: 20),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // STATS CARDS
  // ============================================================
  Widget _buildStatsCards() {
    final stats = [
      {'title': 'Total Stores', 'value': _stats['total_stores'] ?? 0, 'subtitle': 'Approved stores', 'icon': Icons.store_rounded, 'color': const Color(0xFF22C55E), 'index': 2},
      {'title': 'Total Customers', 'value': _stats['total_customers'] ?? 0, 'subtitle': 'Registered users', 'icon': Icons.people_rounded, 'color': const Color(0xFFF97316), 'index': 3},
      {'title': 'Total Orders', 'value': _stats['total_orders'] ?? 0, 'subtitle': 'All time orders', 'icon': Icons.shopping_cart_rounded, 'color': const Color(0xFF3B82F6), 'index': 5},
      {'title': 'Revenue Generated', 'value': '₹${((_stats['revenue_generated'] ?? 0) as num).toStringAsFixed(0)}', 'subtitle': 'From confirmed orders', 'icon': Icons.currency_rupee_rounded, 'color': const Color(0xFFA855F7), 'index': 6},
    ];

    return Row(
      children: stats.asMap().entries.map((entry) {
        final isLast = entry.key == stats.length - 1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 16),
            child: _statCard(
              entry.value['title'] as String,
              entry.value['value'].toString(),
              entry.value['subtitle'] as String,
              entry.value['icon'] as IconData,
              entry.value['color'] as Color,
              () => _navigateTo(entry.value['index'] as int),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _statCard(String title, String value, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(height: 10),
                    Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Expanded(child: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 11), overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================
  Widget _buildQuickActions() {
    final actions = [
      {'title': 'Approve Stores', 'subtitle': '${_stats['pending_stores'] ?? 0} pending', 'icon': Icons.approval_rounded, 'color1': const Color(0xFFEC4899), 'color2': const Color(0xFFF43F5E), 'index': 1},
      {'title': 'View Orders', 'subtitle': '${_stats['new_orders'] ?? 0} new', 'icon': Icons.receipt_long_rounded, 'color1': const Color(0xFF3B82F6), 'color2': const Color(0xFF06B6D4), 'index': 5},
      {'title': 'Manage Stores', 'subtitle': '${_stats['total_stores'] ?? 0} total', 'icon': Icons.storefront_rounded, 'color1': const Color(0xFF22C55E), 'color2': const Color(0xFF10B981), 'index': 2},
      {'title': 'Support Tickets', 'subtitle': '${_stats['active_tickets'] ?? 0} active', 'icon': Icons.headset_mic_rounded, 'color1': const Color(0xFF8B5CF6), 'color2': const Color(0xFFA855F7), 'index': 7},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [const Color(0xFF00D4AA).withValues(alpha: 0.2), const Color(0xFF00B4D8).withValues(alpha: 0.2)]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.flash_on_rounded, color: Color(0xFF00D4AA), size: 18),
            ),
            const SizedBox(width: 12),
            const Text('Quick Actions', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: actions.asMap().entries.map((entry) {
            final isLast = entry.key == actions.length - 1;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : 16),
                child: _quickActionCard(
                  entry.value['title'] as String,
                  entry.value['subtitle'] as String,
                  entry.value['icon'] as IconData,
                  entry.value['color1'] as Color,
                  entry.value['color2'] as Color,
                  () => _navigateTo(entry.value['index'] as int),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _quickActionCard(String title, String subtitle, IconData icon, Color color1, Color color2, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color1.withValues(alpha: 0.12), color2.withValues(alpha: 0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color1.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color1, color2]),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: color1.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3)),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(color: color1.withValues(alpha: 0.9), fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: color1.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.arrow_forward_rounded, color: color1, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RECENT ACTIVITIES
  // ============================================================
  Widget _buildRecentActivities() {
    final activities = _activities.isNotEmpty ? _activities : [
      {'type': 'store_approval', 'icon': 'check_circle', 'color': 'green', 'title': 'No pending store approvals', 'subtitle': 'All caught up', 'count': 0},
      {'type': 'new_orders', 'icon': 'check_circle', 'color': 'green', 'title': 'No new orders', 'subtitle': 'All caught up', 'count': 0},
      {'type': 'support_tickets', 'icon': 'support_agent', 'color': 'purple', 'title': 'Support center ready', 'subtitle': 'All tickets resolved', 'count': 0},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Color(0xFF3B82F6), size: 18),
                  ),
                  const SizedBox(width: 12),
                  const Text('Recent Activities', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              ),
              TextButton.icon(
                onPressed: () => _navigateTo(7), // Support page
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('View All'),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF3B82F6)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...activities.map((activity) => _activityItem(activity)).toList(),
        ],
      ),
    );
  }

  Widget _activityItem(Map<String, dynamic> activity) {
    final colorStr = activity['color'] ?? 'green';
    final color = colorStr == 'green' ? const Color(0xFF22C55E) 
                : colorStr == 'red' ? const Color(0xFFEF4444) 
                : colorStr == 'orange' ? const Color(0xFFF97316)
                : colorStr == 'purple' ? const Color(0xFF8B5CF6)
                : const Color(0xFF3B82F6);
    
    IconData icon;
    switch (activity['icon']) {
      case 'check_circle': icon = Icons.check_circle_rounded; break;
      case 'shopping_cart': icon = Icons.shopping_cart_rounded; break;
      case 'support_agent': icon = Icons.headset_mic_rounded; break;
      case 'store': icon = Icons.store_rounded; break;
      default: icon = Icons.info_rounded;
    }

    final count = activity['count'] ?? 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // Navigate based on activity type
          if (activity['type'] == 'store_approval') _navigateTo(1);
          else if (activity['type'] == 'new_orders') _navigateTo(5);
          else if (activity['type'] == 'support_tickets') _navigateTo(7);
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity['title'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(activity['subtitle'] ?? '', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('$count', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
