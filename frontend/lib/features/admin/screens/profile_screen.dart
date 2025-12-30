// ============================================================
// profile_screen.dart - Premium Admin Profile
// ============================================================
// Beautiful, dynamic admin profile with animations,
// glassmorphism, and premium SoApp branding.
// Additional features: Activity log, quick stats, settings
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/services/auth_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
  Map<String, dynamic> _profile = {};
  
  // Settings toggles
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _twoFactorAuth = false;
  
  // Animation controllers - nullable to handle hot reload
  AnimationController? _fadeController;
  AnimationController? _slideController;
  Animation<double>? _fadeAnimation;
  Animation<Offset>? _slideAnimation;
  bool _animationsInitialized = false;
  
  // Editable fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String _selectedRegion = 'Global';
  
  final List<String> _regions = [
    'Global', 'North America', 'Europe', 'Asia Pacific', 'Latin America', 'Middle East', 'Africa',
  ];

  // Mock activity log
  final List<Map<String, dynamic>> _recentActivity = [
    {'action': 'Approved store "DMart Express"', 'time': '2 hours ago', 'icon': Icons.check_circle, 'color': Color(0xFF22C55E)},
    {'action': 'Updated revenue settings', 'time': '5 hours ago', 'icon': Icons.settings, 'color': Color(0xFF3B82F6)},
    {'action': 'Resolved support ticket #1234', 'time': '1 day ago', 'icon': Icons.support_agent, 'color': Color(0xFFA855F7)},
    {'action': 'Added new RFID batch', 'time': '2 days ago', 'icon': Icons.nfc, 'color': Color(0xFFF97316)},
  ];

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadProfile();
  }

  void _initAnimations() {
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController!, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController!, curve: Curves.easeOutCubic),
    );
    _animationsInitialized = true;
  }

  @override
  void dispose() {
    _fadeController?.dispose();
    _slideController?.dispose();

    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getAdminProfile();
      if (result['success'] && mounted) {
        final profile = result['profile'] ?? {};
        setState(() {
          _profile = profile;
          _nameController.text = profile['full_name'] ?? '';
          _emailController.text = profile['email'] ?? '';
          _phoneController.text = profile['phone'] ?? '';
          _selectedRegion = profile['region'] ?? 'Global';
        });
        _fadeController?.forward();
        _slideController?.forward();
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  void _toggleEdit() {
    setState(() => _isEditing = !_isEditing);
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    
    try {
      final result = await ApiService.updateAdminProfile(
        fullName: _nameController.text,
        phone: _phoneController.text,
        region: _selectedRegion,
      );
      
      if (result['success'] && mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                const Text('Profile saved successfully'),
              ],
            ),
            backgroundColor: const Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        _loadProfile();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to save profile'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      await AuthStorage.clearToken();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || !_animationsInitialized) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Loading profile...', style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Profile Card
          _buildHeroCard(),
          
          const SizedBox(height: 24),
          
          // Quick Stats Row
          _buildQuickStats(),
          
          const SizedBox(height: 24),
          
          // Main Content - Two Columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column - Profile Details & Settings
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    _buildProfileDetails(),
                    const SizedBox(height: 24),
                    _buildSecurityRow(),
                    const SizedBox(height: 24),
                    _buildNotificationSettings(),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Right Column - Activity & Sessions
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildRecentActivity(),
                    const SizedBox(height: 24),
                    _buildActiveSessions(),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // System Information
          _buildSystemInfo(),
          
          const SizedBox(height: 32),
          
          // Action Buttons
          _buildActionButtons(),
        ],
      ),
    );

    // Wrap with animations if available
    if (_fadeAnimation != null && _slideAnimation != null) {
      return FadeTransition(
        opacity: _fadeAnimation!,
        child: SlideTransition(
          position: _slideAnimation!,
          child: content,
        ),
      );
    }
    
    return content;
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1A1A2E), const Color(0xFF1A1A2E).withValues(alpha: 0.9)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00D4AA).withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: const Color(0xFF00D4AA).withValues(alpha: 0.1), blurRadius: 30, offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        children: [
          // Gradient overlays
          Positioned(
            top: -50, right: -50,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [const Color(0xFF00D4AA).withValues(alpha: 0.3), Colors.transparent]),
              ),
            ),
          ),
          Positioned(
            bottom: -30, left: -30,
            child: Container(
              width: 150, height: 150,
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [const Color(0xFF00B4D8).withValues(alpha: 0.2), Colors.transparent]),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(32),
            child: Row(
              children: [
                // Avatar with gradient border
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]).createShader(bounds),
                          child: const Text('SoApp', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_profile['full_name'] ?? 'Admin', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _badge('Super Admin', const Color(0xFF00D4AA), Icons.admin_panel_settings),
                          const SizedBox(width: 12),
                          _statusBadge('Active', const Color(0xFF22C55E)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _infoChip(Icons.email_outlined, _profile['email'] ?? ''),
                          const SizedBox(width: 16),
                          _infoChip(Icons.public_outlined, _selectedRegion),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white38),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white54, fontSize: 13)),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(child: _quickStatCard('Stores Approved', '24', Icons.store_outlined, const Color(0xFF22C55E), '+3 this week')),
        const SizedBox(width: 16),
        Expanded(child: _quickStatCard('Tickets Resolved', '156', Icons.check_circle_outline, const Color(0xFF3B82F6), '98% rate')),
        const SizedBox(width: 16),
        Expanded(child: _quickStatCard('RFID Batches', '12', Icons.nfc, const Color(0xFFA855F7), '600 tags')),
        const SizedBox(width: 16),
        Expanded(child: _quickStatCard('Days Active', '45', Icons.calendar_today_outlined, const Color(0xFFF97316), 'Since join')),
      ],
    );
  }

  Widget _quickStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Text(value, style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
          Text(subtitle, style: TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildProfileDetails() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(16)),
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
                      gradient: LinearGradient(colors: [const Color(0xFF00D4AA).withValues(alpha: 0.2), const Color(0xFF00B4D8).withValues(alpha: 0.2)]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_outline, color: Color(0xFF00D4AA), size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('Profile Information', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              ),
              _buildEditButton(),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildField('Admin ID', _profile['id']?.toString().substring(0, 12) ?? 'N/A', Icons.badge_outlined, false)),
              const SizedBox(width: 24),
              Expanded(child: _buildField('Full Name', _nameController, Icons.person_outline, _isEditing)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildField('Email Address', _emailController, Icons.email_outlined, false)),
              const SizedBox(width: 24),
              Expanded(child: _buildRegionDropdown()),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildField('Role', 'Super Admin', Icons.admin_panel_settings_outlined, false)),
              const SizedBox(width: 24),
              Expanded(child: _buildField('Member Since', _formatDate(_profile['created_at']), Icons.calendar_today_outlined, false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton() {
    if (_isEditing) {
      return Row(
        children: [
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveProfile,
            icon: _isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check, size: 16),
            label: Text(_isSaving ? 'Saving...' : 'Save'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () { _toggleEdit(); _loadProfile(); },
            icon: const Icon(Icons.close, size: 16),
            label: const Text('Cancel'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white54, side: const BorderSide(color: Colors.white24), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          ),
        ],
      );
    }
    return OutlinedButton.icon(
      onPressed: _toggleEdit,
      icon: const Icon(Icons.edit_outlined, size: 16),
      label: const Text('Edit Profile'),
      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF3B82F6), side: BorderSide(color: const Color(0xFF3B82F6).withValues(alpha: 0.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
    );
  }

  Widget _buildField(String label, dynamic value, IconData icon, bool editable) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          padding: EdgeInsets.all(editable ? 0 : 14),
          decoration: BoxDecoration(
            color: const Color(0xFF252540),
            borderRadius: BorderRadius.circular(12),
            border: editable ? Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.5)) : null,
          ),
          child: Row(
            children: [
              if (!editable) ...[Icon(icon, size: 18, color: Colors.white38), const SizedBox(width: 12)],
              Expanded(
                child: editable && value is TextEditingController
                    ? TextField(
                        controller: value,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          prefixIcon: Icon(icon, size: 18, color: const Color(0xFF3B82F6)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        ),
                      )
                    : Text(value is TextEditingController ? value.text : value.toString(), style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegionDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Region', style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: _isEditing ? 12 : 14, vertical: _isEditing ? 4 : 14),
          decoration: BoxDecoration(
            color: const Color(0xFF252540),
            borderRadius: BorderRadius.circular(12),
            border: _isEditing ? Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.5)) : null,
          ),
          child: Row(
            children: [
              Icon(Icons.public_outlined, size: 18, color: _isEditing ? const Color(0xFF3B82F6) : Colors.white38),
              const SizedBox(width: 12),
              Expanded(
                child: _isEditing
                    ? DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRegion,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF252540),
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          icon: Icon(Icons.keyboard_arrow_down, color: const Color(0xFF3B82F6)),
                          items: _regions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                          onChanged: (val) => setState(() => _selectedRegion = val ?? 'Global'),
                        ),
                      )
                    : Text(_selectedRegion, style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityRow() {
    return Row(
      children: [
        Expanded(child: _securityCard('Authentication', 'Secured with JWT', Icons.shield_outlined, const Color(0xFF22C55E), 'Secure')),
        const SizedBox(width: 16),
        Expanded(child: _securityCard('Permissions', 'Full access granted', Icons.verified_user_outlined, const Color(0xFF3B82F6), 'Full Access')),
      ],
    );
  }

  Widget _securityCard(String title, String subtitle, IconData icon, Color color, String badge) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: color, size: 14),
                    const SizedBox(width: 4),
                    Text(badge, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_outlined, color: const Color(0xFFF97316), size: 20),
              const SizedBox(width: 10),
              const Text('Notification Settings', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 20),
          _settingToggle('Email Notifications', 'Receive updates via email', Icons.email_outlined, _emailNotifications, (v) => setState(() => _emailNotifications = v)),
          const SizedBox(height: 16),
          _settingToggle('Push Notifications', 'Receive real-time alerts', Icons.notifications_active_outlined, _pushNotifications, (v) => setState(() => _pushNotifications = v)),
          const SizedBox(height: 16),
          _settingToggle('Two-Factor Authentication', 'Extra security layer', Icons.security_outlined, _twoFactorAuth, (v) => setState(() => _twoFactorAuth = v)),
        ],
      ),
    );
  }

  Widget _settingToggle(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF252540),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
                Text(subtitle, style: TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF00D4AA),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.history, color: const Color(0xFF3B82F6), size: 20),
                  const SizedBox(width: 10),
                  const Text('Recent Activity', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              TextButton(
                onPressed: () {},
                child: const Text('View All', style: TextStyle(color: Color(0xFF3B82F6), fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._recentActivity.map((activity) => _activityItem(activity)),
        ],
      ),
    );
  }

  Widget _activityItem(Map<String, dynamic> activity) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: (activity['color'] as Color).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(activity['icon'] as IconData, color: activity['color'] as Color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity['action'] as String, style: const TextStyle(color: Colors.white, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(activity['time'] as String, style: TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSessions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.devices, color: const Color(0xFFA855F7), size: 20),
              const SizedBox(width: 10),
              const Text('Active Sessions', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          _sessionItem('Chrome on macOS', 'Current session', Icons.laptop_mac, true),
          const SizedBox(height: 12),
          _sessionItem('Mobile App', 'Last active 2h ago', Icons.phone_iphone, false),
        ],
      ),
    );
  }

  Widget _sessionItem(String device, String status, IconData icon, bool isCurrent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF252540),
        borderRadius: BorderRadius.circular(12),
        border: isCurrent ? Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.3)) : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: isCurrent ? const Color(0xFF22C55E) : Colors.white54, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device, style: const TextStyle(color: Colors.white, fontSize: 13)),
                Text(status, style: TextStyle(color: isCurrent ? const Color(0xFF22C55E) : Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          if (isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xFF22C55E).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: const Text('Current', style: TextStyle(color: Color(0xFF22C55E), fontSize: 10, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  Widget _buildSystemInfo() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color(0xFF1A1A2E), const Color(0xFF1A1A2E).withValues(alpha: 0.95)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white38, size: 18),
              const SizedBox(width: 8),
              const Text('System Information', style: TextStyle(color: Colors.white54, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _systemItem('SoApp', 'Platform', const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]))),
              Container(width: 1, height: 50, color: Colors.white10),
              Expanded(child: _systemItem('v1.0.0', 'Version', null)),
              Container(width: 1, height: 50, color: Colors.white10),
              Expanded(child: _systemItem('Online', 'Status', null, statusColor: const Color(0xFF22C55E))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _systemItem(String value, String label, Gradient? gradient, {Color? statusColor}) {
    return Column(
      children: [
        gradient != null
            ? ShaderMask(shaderCallback: (bounds) => gradient.createShader(bounds), child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)))
            : Text(value, style: TextStyle(color: statusColor ?? Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white38, fontSize: 12)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.download_outlined, size: 18),
          label: const Text('Export Data'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF3B82F6),
            side: const BorderSide(color: Color(0xFF3B82F6)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
        const SizedBox(width: 16),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Logout'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            side: const BorderSide(color: Colors.redAccent),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
      ],
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      final months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }
}
