// ============================================================
// admin_dashboard.dart - Production-Level Admin Dashboard
// ============================================================
// Professional admin panel with enhanced sidebar navigation
// matching production-level designs.
//
// Features:
// - Premium gradient sidebar with animated hover states
// - Professional header with notifications
// - Collapsible navigation with section dividers
// - Admin profile section at bottom
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/services/api_service.dart';

// Import screens
import 'screens/overview_screen.dart';
import 'screens/approve_stores_screen.dart';
import 'screens/view_stores_screen.dart';
import 'screens/view_customers_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/revenue_screen.dart';
import 'screens/rfid_requests_screen.dart';
import 'screens/support_screen.dart';
import 'screens/profile_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  int? _hoveredIndex;
  
  // User info
  String _userName = 'Admin';
  String _userRole = 'Super Admin';
  String _userEmail = 'admin@soapp.com';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final result = await ApiService.getCurrentUser();
      if (result['success'] && mounted) {
        final user = result['user'] as Map<String, dynamic>?;
        setState(() {
          _userName = user?['full_name'] ?? 'Admin';
          _userEmail = user?['email'] ?? 'admin@soapp.com';
          _userRole = user?['role'] == 'admin' ? 'Super Admin' : 'Admin';
        });
      }
    } catch (e) {
      debugPrint('Error loading user info: $e');
    }
  }

  Future<void> _logout() async {
    await AuthStorage.clearToken();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F23),
      body: Row(
        children: [
          // Premium Sidebar
          _buildSidebar(),
          
          // Main content
          Expanded(
            child: Column(
              children: [
                // Top header bar
                _buildHeader(),
                
                // Page content
                Expanded(child: _getSelectedScreen()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PREMIUM SIDEBAR
  // ============================================================
  Widget _buildSidebar() {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: Color(0xFF12122A),
        border: Border(right: BorderSide(color: Color(0xFF252540), width: 1)),
      ),
      child: Column(
        children: [
          // Logo Section with Gradient Accent
          _buildLogoSection(),
          
          const SizedBox(height: 8),
          
          // Navigation
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Menu Section
                  _sectionLabel('MAIN MENU'),
                  _navItem(0, Icons.grid_view_rounded, 'Overview'),
                  _navItem(4, Icons.receipt_long_outlined, 'Orders'),
                  _navItem(5, Icons.trending_up_rounded, 'Revenue'),
                  
                  const SizedBox(height: 16),
                  
                  // Store Management Section
                  _sectionLabel('STORE MANAGEMENT'),
                  _navItem(1, Icons.add_business_rounded, 'Approve Stores'),
                  _navItem(2, Icons.store_outlined, 'View Stores'),
                  _navItem(6, Icons.nfc_rounded, 'RFID Requests'),
                  
                  const SizedBox(height: 16),
                  
                  // User Management Section
                  _sectionLabel('USER MANAGEMENT'),
                  _navItem(3, Icons.people_outline, 'View Customers'),
                  _navItem(7, Icons.support_agent_outlined, 'Support'),
                  
                  const SizedBox(height: 16),
                  
                  // Settings Section
                  _sectionLabel('SETTINGS'),
                  _navItem(8, Icons.person_outline, 'Profile'),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          // Admin Profile Section at Bottom
          _buildAdminProfile(),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1A35), Color(0xFF12122A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          // Logo with gradient
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D4AA).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'S',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SoApp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
                ).createShader(bounds),
                child: const Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white38,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String title) {
    final isSelected = _selectedIndex == index;
    final isHovered = _hoveredIndex == index;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: !isSelected && isHovered ? const Color(0xFF1F1F3A) : null,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF00D4AA).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected 
                    ? Colors.black 
                    : isHovered 
                        ? const Color(0xFF00D4AA) 
                        : Colors.white60,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected 
                        ? Colors.black 
                        : isHovered 
                            ? Colors.white 
                            : Colors.white70,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminProfile() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Row(
        children: [
          // Avatar with gradient border
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
              ),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF1A1A35),
              child: Text(
                _userName.isNotEmpty ? _userName[0].toUpperCase() : 'A',
                style: const TextStyle(
                  color: Color(0xFF00D4AA),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _userRole,
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white38, size: 18),
            color: const Color(0xFF252540),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            offset: const Offset(0, -80),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline, color: Colors.white70, size: 18),
                    SizedBox(width: 10),
                    Text('View Profile', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Color(0xFFEF4444), size: 18),
                    SizedBox(width: 10),
                    Text('Logout', style: TextStyle(color: Color(0xFFEF4444))),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'logout') _logout();
              if (value == 'profile') setState(() => _selectedIndex = 8);
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PREMIUM HEADER
  // ============================================================
  Widget _buildHeader() {
    final screenTitles = [
      'Overview', 'Approve Stores', 'View Stores', 'View Customers',
      'Orders', 'Revenue', 'RFID Requests', 'Support', 'Profile'
    ];
    
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: const Color(0xFF12122A),
        border: const Border(bottom: BorderSide(color: Color(0xFF252540))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Page Title with breadcrumb style
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D4AA).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getScreenIcon(_selectedIndex),
                  color: const Color(0xFF00D4AA),
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    screenTitles[_selectedIndex],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Admin Dashboard',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          
          const Spacer(),
          
          // Search bar
          Container(
            width: 280,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A35),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF252540)),
            ),
            child: TextField(
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search anything...',
                hintStyle: TextStyle(color: Colors.white30, fontSize: 13),
                prefixIcon: Icon(Icons.search, color: const Color(0xFF00D4AA), size: 18),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Notification bell
          _headerIconButton(
            Icons.notifications_outlined,
            badgeCount: 3,
            onPressed: () {},
          ),
          
          const SizedBox(width: 8),
          
          // Settings
          _headerIconButton(
            Icons.settings_outlined,
            onPressed: () => setState(() => _selectedIndex = 8),
          ),
          
          const SizedBox(width: 16),
          
          // Date/time
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A35),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF252540)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: Color(0xFF00D4AA), size: 14),
                const SizedBox(width: 8),
                Text(
                  _formatDate(),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerIconButton(IconData icon, {int? badgeCount, VoidCallback? onPressed}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF252540)),
          ),
          child: Stack(
            children: [
              Center(child: Icon(icon, color: Colors.white60, size: 20)),
              if (badgeCount != null && badgeCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getScreenIcon(int index) {
    const icons = [
      Icons.grid_view_rounded,
      Icons.add_business_rounded,
      Icons.store_outlined,
      Icons.people_outline,
      Icons.receipt_long_outlined,
      Icons.trending_up_rounded,
      Icons.nfc_rounded,
      Icons.support_agent_outlined,
      Icons.person_outline,
    ];
    return icons[index];
  }

  String _formatDate() {
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${now.day} ${months[now.month - 1]}, ${now.year}';
  }

  // ============================================================
  // SCREEN SELECTION
  // ============================================================
  Widget _getSelectedScreen() {
    switch (_selectedIndex) {
      case 0:
        return OverviewScreen(onNavigate: (index) => setState(() => _selectedIndex = index));
      case 1:
        return const ApproveStoresScreen();
      case 2:
        return const ViewStoresScreen();
      case 3:
        return const ViewCustomersScreen();
      case 4:
        return const OrdersScreen();
      case 5:
        return const RevenueScreen();
      case 6:
        return const RfidRequestsScreen();
      case 7:
        return const SupportScreen();
      case 8:
        return const ProfileScreen();
      default:
        return OverviewScreen(onNavigate: (index) => setState(() => _selectedIndex = index));
    }
  }
}
