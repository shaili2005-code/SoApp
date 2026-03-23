// ============================================================
// profile_screen.dart - Customer Profile with Real Data
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/features/customer/auth/login_screen.dart';
import 'package:soapp/features/customer/profile/edit_profile_screen.dart';
import 'package:soapp/features/customer/orders/orders_screen.dart';
import 'package:soapp/features/customer/profile/order_history_screen.dart';
import 'package:soapp/features/customer/support/support_home_screen.dart';
import 'package:soapp/utils/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  String _fullName = '';
  String _email = '';
  String _phone = '';
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final result = await ApiService.getCurrentUser();
      if (mounted && result['success']) {
        final user = result['user'] as Map<String, dynamic>?;
        setState(() {
          _fullName = user?['full_name'] ?? user?['email']?.split('@').first ?? 'User';
          _email = user?['email'] ?? '';
          _phone = user?['phone'] ?? '';
          _avatarUrl = user?['avatar_url'];
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    await AuthStorage.clearSession();
    if (context.mounted) {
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
        title: Text('My Profile', style: AppTextStyles.heading),
        centerTitle: false,
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // User Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                         Container(
                           width: 60,
                           height: 60,
                           decoration: BoxDecoration(
                             shape: BoxShape.circle,
                             color: AppColors.primary.withValues(alpha: 0.1),
                           ),
                           child: _avatarUrl != null && _avatarUrl!.isNotEmpty
                               ? ClipOval(
                                   child: Image.network(
                                     _avatarUrl!,
                                     fit: BoxFit.cover,
                                     width: 60,
                                     height: 60,
                                     errorBuilder: (_, __, ___) =>
                                         Icon(Icons.person, size: 30, color: AppColors.primary),
                                   ),
                                 )
                               : Icon(Icons.person, size: 30, color: AppColors.primary),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Text(
                                 _fullName.isNotEmpty ? _fullName : 'Customer',
                                 style: AppTextStyles.heading,
                                 overflow: TextOverflow.ellipsis,
                               ),
                               const SizedBox(height: 2),
                               Text(
                                 _email.isNotEmpty ? _email : (_phone.isNotEmpty ? _phone : 'No contact info'),
                                 style: AppTextStyles.body,
                                 overflow: TextOverflow.ellipsis,
                               ),
                             ],
                           ),
                         ),
                         TextButton(
                           onPressed: () async {
                             await Navigator.push(
                               context,
                               MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                             );
                             // Reload user data when returning from edit
                             _loadUserData();
                           },
                           child: Text('Edit', style: TextStyle(color: AppColors.primary)),
                         ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Options List
                  _buildOptionGroup([
                    _buildOptionTile(Icons.shopping_bag_outlined, 'My Orders', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen()),
                      );
                    }),
                    _buildOptionTile(Icons.history_rounded, 'Order History', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                      );
                    }),
                  ]),
                  
                   const SizedBox(height: 16),
                   
                   _buildOptionGroup([
                    _buildOptionTile(Icons.help_outline, 'Help & Support', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SupportHomeScreen()),
                      );
                    }),
                    _buildOptionTile(Icons.info_outline, 'About Us', () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: AppColors.surface,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        builder: (_) => Padding(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40, height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.storefront_rounded, size: 36, color: AppColors.primary),
                              ),
                              const SizedBox(height: 16),
                              Text('SoApp', style: AppTextStyles.display.copyWith(fontSize: 24)),
                              const SizedBox(height: 4),
                              Text('v1.0.0', style: AppTextStyles.caption),
                              const SizedBox(height: 16),
                              Text(
                                'SoApp is a Scan & Go retail platform that lets you walk into any partner store, scan products with NFC, pay digitally, and walk out — no queues, no hassle.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.5),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _aboutFeature(Icons.nfc_rounded, 'NFC Scan'),
                                  _aboutFeature(Icons.payment_rounded, 'Digital Pay'),
                                  _aboutFeature(Icons.qr_code_rounded, 'QR Exit'),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Built with ❤️ by Team SoApp',
                                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ]),
                   
                   const SizedBox(height: 32),
                   
                   // Logout
                   SizedBox(
                     width: double.infinity,
                     child: TextButton(
                       onPressed: () => _handleLogout(context),
                       style: TextButton.styleFrom(
                         padding: const EdgeInsets.symmetric(vertical: 16),
                         backgroundColor: AppColors.surfaceAlt,
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                       ),
                       child: const Text('Log Out', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                     ),
                   ),
                ],
              ),
            ),
    );
  }
  
  Widget _buildOptionGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final widget = entry.value;
          final isLast = index == children.length - 1;
          
          return Column(
            children: [
              widget,
              if (!isLast) 
                const Divider(height: 1, indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildOptionTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
      title: Text(title, style: AppTextStyles.subheading.copyWith(fontSize: 15)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _aboutFeature(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 24, color: AppColors.primary),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
