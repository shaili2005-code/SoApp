// ============================================================
// dashboard_screen.dart - Admin Dashboard Overview
// ============================================================
// Features:
// - Real-time stats from API
// - Animated stats cards with gradients
// - Quick action buttons
// - Recent activities feed from API
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Real data from API
  bool _isLoading = true;
  int _totalStores = 0;
  int _totalCustomers = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0;
  int _pendingStores = 0;
  int _newOrders = 0;
  int _activeTickets = 0;
  List<Map<String, dynamic>> _recentActivities = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load stats and activities in parallel
      final results = await Future.wait([
        ApiService.getAdminDashboardStats(),
        ApiService.getAdminActivities(),
      ]);
      
      final statsResult = results[0];
      final activitiesResult = results[1];
      
      if (mounted) {
        if (statsResult['success']) {
          final data = statsResult['data'];
          setState(() {
            _totalStores = data['total_stores'] ?? 0;
            _totalCustomers = data['total_customers'] ?? 0;
            _totalOrders = data['total_orders'] ?? 0;
            _totalRevenue = (data['revenue_generated'] ?? 0).toDouble();
            _pendingStores = data['pending_stores'] ?? 0;
            _newOrders = data['new_orders'] ?? 0;
            _activeTickets = data['active_tickets'] ?? 0;
          });
        }
        
        if (activitiesResult['success']) {
          setState(() {
            _recentActivities = (activitiesResult['activities'] as List?)
                ?.map((a) => a as Map<String, dynamic>)
                .toList() ?? [];
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(),
            
            const SizedBox(height: 24),
            
            // Stats Cards
            _isLoading ? _buildLoadingStats() : _buildStatsGrid(),
            
            const SizedBox(height: 32),
            
            // Quick Actions
            _buildQuickActions(),
            
            const SizedBox(height: 32),
            
            // Recent Activities
            _buildRecentActivities(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingStats() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.8,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard Overview',
                style: AppTextStyles.heading.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 4),
              Text(
                "Welcome back! Here's what's happening with SoApp today.",
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _loadDashboardData,
          icon: Icon(
            Icons.refresh_rounded,
            color: _isLoading ? AppColors.primary : AppColors.textMuted,
          ),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      _StatData(
        title: 'Total Stores',
        value: _totalStores.toString(),
        subtitle: 'All approved',
        icon: Icons.store_rounded,
        color: const Color(0xFF2DD4BF),
        gradient: [const Color(0xFF2DD4BF), const Color(0xFF22D3EE)],
      ),
      _StatData(
        title: 'Total Customers',
        value: _totalCustomers.toString(),
        subtitle: 'Registered users',
        icon: Icons.people_alt_rounded,
        color: const Color(0xFF8B5CF6),
        gradient: [const Color(0xFF8B5CF6), const Color(0xFFA855F7)],
      ),
      _StatData(
        title: 'Total Orders',
        value: _totalOrders.toString(),
        subtitle: _newOrders > 0 ? '$_newOrders new' : 'No new orders',
        icon: Icons.shopping_cart_rounded,
        color: const Color(0xFF6366F1),
        gradient: [const Color(0xFF6366F1), const Color(0xFF818CF8)],
      ),
      _StatData(
        title: 'Revenue Generated',
        value: '₹${_totalRevenue.toStringAsFixed(0)}',
        subtitle: 'From confirmed orders',
        icon: Icons.attach_money_rounded,
        color: const Color(0xFF22C55E),
        gradient: [const Color(0xFF22C55E), const Color(0xFF4ADE80)],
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
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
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
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      stat.value,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stat.subtitle,
                      style: TextStyle(
                        color: AppColors.textMuted,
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
      },
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(
        title: 'Approve\nStores',
        subtitle: '$_pendingStores pending',
        icon: Icons.check_circle_outline_rounded,
        color: _pendingStores > 0 ? const Color(0xFFFF6B6B) : const Color(0xFF22C55E),
      ),
      _QuickAction(
        title: 'View\nOrders',
        subtitle: '$_newOrders new',
        icon: Icons.shopping_cart_outlined,
        color: const Color(0xFF2DD4BF),
      ),
      _QuickAction(
        title: 'Manage\nStores',
        subtitle: '$_totalStores total',
        icon: Icons.store_rounded,
        color: const Color(0xFF6366F1),
      ),
      _QuickAction(
        title: 'Support\nTickets',
        subtitle: '$_activeTickets active',
        icon: Icons.support_agent_rounded,
        color: const Color(0xFFF59E0B),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.subheading.copyWith(fontSize: 18),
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
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.glassBorder.withValues(alpha: 0.2),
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
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      action.subtitle,
                      style: TextStyle(
                        color: AppColors.textMuted,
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

  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activities',
          style: AppTextStyles.subheading.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.glassBorder.withValues(alpha: 0.2),
            ),
          ),
          child: _recentActivities.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('No recent activities', style: TextStyle(color: Colors.grey)),
                  ),
                )
              : Column(
                  children: _recentActivities.asMap().entries.map((entry) {
                    final index = entry.key;
                    final activity = entry.value;
                    return Column(
                      children: [
                        _buildActivityItem(activity),
                        if (index < _recentActivities.length - 1)
                          Divider(color: AppColors.glassBorder.withValues(alpha: 0.2), height: 1),
                      ],
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  IconData _getActivityIcon(String? iconName) {
    switch (iconName) {
      case 'store':
        return Icons.store_rounded;
      case 'check_circle':
        return Icons.check_circle_rounded;
      case 'shopping_cart':
        return Icons.shopping_cart_rounded;
      case 'support_agent':
        return Icons.support_agent_rounded;
      case 'person_add':
        return Icons.person_add_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  Color _getActivityColor(String? colorName) {
    switch (colorName) {
      case 'green':
        return const Color(0xFF22C55E);
      case 'orange':
        return const Color(0xFFF59E0B);
      case 'blue':
        return const Color(0xFF6366F1);
      case 'red':
        return const Color(0xFFFF6B6B);
      case 'gray':
        return Colors.grey;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final icon = _getActivityIcon(activity['icon']);
    final color = _getActivityColor(activity['color']);
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['title'] ?? '',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  activity['subtitle'] ?? '',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.visibility_outlined,
            color: AppColors.textMuted,
            size: 20,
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
