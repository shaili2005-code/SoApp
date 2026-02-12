// ============================================================
// store_dashboard.dart - Store Manager Dashboard
// ============================================================
// Professional store panel with sidebar navigation
// Features:
// - Orange/Amber gradient sidebar (distinct from Admin's cyan)
// - Navigation: Overview, Products, Orders, RFID Tags, Profile
// - Premium header with store info
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/services/api_service.dart';

// Import screens
import 'screens/store_overview_screen.dart';
import 'screens/products_screen.dart';
import 'screens/store_orders_screen.dart';
import 'screens/rfid_tags_screen.dart';
import 'screens/store_profile_screen.dart';

class StoreDashboard extends StatefulWidget {
  const StoreDashboard({super.key});

  @override
  State<StoreDashboard> createState() => _StoreDashboardState();
}

class _StoreDashboardState extends State<StoreDashboard> {
  int _selectedIndex = 0;
  int? _hoveredIndex;
  
  // Store info
  String _storeName = 'My Store';
  String _storeEmail = 'store@soapp.com';

  @override
  void initState() {
    super.initState();
    _loadStoreInfo();
  }

  Future<void> _loadStoreInfo() async {
    try {
      // First get user info for the email display
      final userResult = await ApiService.getCurrentUser();
      if (userResult['success'] && mounted) {
        final user = userResult['user'] as Map<String, dynamic>?;
        setState(() {
          _storeEmail = user?['email'] ?? 'store@soapp.com';
        });
      }

      // Then get the real store name from the store profile
      final storeResult = await ApiService.getStoreProfile();
      if (storeResult['success'] == true && mounted) {
        final data = storeResult['data'] as Map<String, dynamic>;
        setState(() {
          _storeName = data['name'] ?? 'My Store';
        });
      }
    } catch (e) {
      debugPrint('Error loading store info: $e');
    }
  }

  Future<void> _logout() async {
    await AuthStorage.clearToken();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  // Store theme colors (Orange/Amber)
  static const Color primaryColor = Color(0xFFF59E0B);
  static const Color primaryLight = Color(0xFFFBBF24);
  static const Color bgDark = Color(0xFF0F0F23);
  static const Color sidebarBg = Color(0xFF12122A);
  static const Color borderColor = Color(0xFF252540);
  static const Color hoverBg = Color(0xFF1F1F3A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),
          
          // Main content
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(child: _getSelectedScreen()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SIDEBAR
  // ============================================================
  Widget _buildSidebar() {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: sidebarBg,
        border: Border(right: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        children: [
          _buildLogoSection(),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('MAIN MENU'),
                  _navItem(0, Icons.dashboard_rounded, 'Overview'),
                  _navItem(1, Icons.inventory_2_rounded, 'Products'),
                  _navItem(2, Icons.receipt_long_rounded, 'Transactions'),
                  
                  const SizedBox(height: 16),
                  
                  _sectionLabel('MANAGEMENT'),
                  _navItem(3, Icons.nfc_rounded, 'RFID Tags'),
                  
                  const SizedBox(height: 16),
                  
                  _sectionLabel('SETTINGS'),
                  _navItem(4, Icons.store_rounded, 'Store Profile'),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          _buildStoreProfile(),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1A35), sidebarBg],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryColor, primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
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
                  colors: [primaryColor, primaryLight],
                ).createShader(bounds),
                child: const Text(
                  'Store Dashboard',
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
        style: const TextStyle(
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
                    colors: [primaryColor, primaryLight],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: !isSelected && isHovered ? hoverBg : null,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.3),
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
                    ? Colors.white 
                    : isHovered 
                        ? primaryColor 
                        : Colors.white60,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected 
                        ? Colors.white 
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
                    color: Colors.white.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoreProfile() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [primaryColor, primaryLight]),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF1A1A35),
              child: Text(
                _storeName.isNotEmpty ? _storeName[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: primaryColor,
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
                  _storeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Text(
                  'Store Manager',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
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
                    Icon(Icons.store_rounded, color: Colors.white70, size: 18),
                    SizedBox(width: 10),
                    Text('Store Profile', style: TextStyle(color: Colors.white)),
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
              if (value == 'profile') setState(() => _selectedIndex = 4);
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================
  Widget _buildHeader() {
    final screenTitles = ['Overview', 'Products', 'Transactions', 'RFID Tags', 'Store Profile'];
    
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: sidebarBg,
        border: const Border(bottom: BorderSide(color: borderColor)),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getScreenIcon(_selectedIndex),
                  color: primaryColor,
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
                  const Text(
                    'Store Dashboard',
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
              border: Border.all(color: borderColor),
            ),
            child: TextField(
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search products, orders...',
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
                prefixIcon: Icon(Icons.search, color: primaryColor, size: 18),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Notification bell
          _headerIconButton(Icons.notifications_outlined, badgeCount: 2),
          
          const SizedBox(width: 16),
          
          // Date
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A35),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, color: primaryColor, size: 14),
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

  Widget _headerIconButton(IconData icon, {int? badgeCount}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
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
                  gradient: LinearGradient(colors: [primaryColor, primaryLight]),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _getScreenIcon(int index) {
    const icons = [
      Icons.dashboard_rounded,
      Icons.inventory_2_rounded,
      Icons.receipt_long_rounded,
      Icons.nfc_rounded,
      Icons.store_rounded,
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
        return StoreOverviewScreen(
          onNavigate: (index) => setState(() => _selectedIndex = index),
        );
      case 1:
        return const ProductsScreen();
      case 2:
        return const StoreOrdersScreen();
      case 3:
        return const RfidTagsScreen();
      case 4:
        return const StoreProfileScreen();
      default:
        return const StoreOverviewScreen();
    }
  }
}
