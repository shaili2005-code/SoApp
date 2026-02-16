import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/features/customer/auth/login_screen.dart';
import 'package:soapp/utils/theme.dart';

class StoreDashboardScreen extends StatefulWidget {
  const StoreDashboardScreen({super.key});

  @override
  State<StoreDashboardScreen> createState() => _StoreDashboardScreenState();
}

class _StoreDashboardScreenState extends State<StoreDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  
  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    // In a real app, you'd fetch this from ApiService.getStoreDashboard()
    // For now, we'll mock it or use a placeholder if the endpoint isn't ready
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        _stats = {
          'revenue': 1250.00,
          'orders_today': 12,
          'pending_orders': 3,
          'low_stock': 5,
        };
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Store Dashboard', style: AppTextStyles.heading),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Grid
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.3,
                    children: [
                      _buildStatCard(
                        'Total Revenue',
                        '\$${_stats['revenue']}',
                        Icons.monetization_on,
                        AppColors.success,
                      ),
                      _buildStatCard(
                        'Orders Today',
                        '${_stats['orders_today']}',
                        Icons.shopping_bag,
                        AppColors.primary,
                      ),
                      _buildStatCard(
                        'Pending',
                        '${_stats['pending_orders']}',
                        Icons.timer,
                        AppColors.warning,
                      ),
                      _buildStatCard(
                        'Low Stock',
                        '${_stats['low_stock']}',
                        Icons.inventory_2,
                        AppColors.error,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Quick Actions
                  Text('Quick Actions', style: AppTextStyles.heading),
                  const SizedBox(height: 16),
                  
                  _buildActionTile(
                    'Scan Product',
                    'Add inventory via barcode',
                    Icons.qr_code_scanner,
                    () {
                      // Navigate to Scan
                    },
                  ),
                  _buildActionTile(
                    'Manage Orders',
                    'View and fulfill orders',
                    Icons.list_alt,
                    () {
                      // Navigate to Orders
                    },
                  ),
                  _buildActionTile(
                    'Inventory',
                    'Update stock & prices',
                    Icons.shelves,
                    () {
                      // Navigate to Inventory
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              // Trend indicator
              Icon(Icons.arrow_upward, color: Colors.green, size: 16),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(value, style: AppTextStyles.heading.copyWith(fontSize: 20)),
               const SizedBox(height: 4),
               Text(title, style: AppTextStyles.caption),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: AppTextStyles.subheading),
        subtitle: Text(subtitle, style: AppTextStyles.caption),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
      ),
    );
  }
}
