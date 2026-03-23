// ============================================================
// shopping_home_screen.dart — SoApp Home (Reference Design)
// ============================================================
// Matches reference image: map header, "Find Stores Near You",
// store list cards with category tags + distance, popular stores
// horizontal scroll, "Explore Nearby Stores" CTA.
//
// Real-time: polls store list every 30 seconds.
// Location: requests GPS on first load, queries nearby stores.
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/services/auth_storage.dart';
import 'package:soapp/features/customer/shop/store_details_screen.dart';

// ── Brand colours (matches reference blue/white) ──────────────
class _C {
  static const primary = Color(0xFF1565C0);       // Reference deep blue
  static const primaryLight = Color(0xFF1976D2);  // Header gradient end
  static const accent = Color(0xFFFF6D00);        // Orange CTA
  static const bg = Color(0xFFF4F6FA);            // Off-white background
  static const card = Colors.white;
  static const textDark = Color(0xFF0D1B2A);
  static const textMid = Color(0xFF4A5568);
  static const textLight = Color(0xFF9AA5B4);
  static const green = Color(0xFF2E7D32);
  static const greenLight = Color(0xFFE8F5E9);
}

class ShoppingHomeScreen extends StatefulWidget {
  const ShoppingHomeScreen({super.key});

  @override
  State<ShoppingHomeScreen> createState() => _ShoppingHomeScreenState();
}

class _ShoppingHomeScreenState extends State<ShoppingHomeScreen> {
  // ── State ─────────────────────────────────────────────────────
  bool _isLoading = true;
  bool _locationLoading = false;
  String _userName = 'Shopper';
  String _searchQuery = '';
  Position? _currentPosition;

  List<Map<String, dynamic>> _nearbyStores = [];
  List<Map<String, dynamic>> _popularStores = [];
  List<Map<String, dynamic>> _filteredStores = [];

  Timer? _pollTimer;
  final TextEditingController _searchCtrl = TextEditingController();

  // ── Lifecycle ─────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _init();
    // Real-time polling every 30 seconds
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshStores());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Init ──────────────────────────────────────────────────────
  Future<void> _init() async {
    // Load user name in parallel with location fetch
    await Future.wait([_loadUser(), _initLocation()]);
  }

  Future<void> _loadUser() async {
    try {
      final result = await ApiService.getCurrentUser();
      if (result['success'] == true && mounted) {
        final user = result['user'] as Map<String, dynamic>?;
        final name = user?['full_name']?.toString() ?? user?['email']?.toString() ?? 'Shopper';
        setState(() => _userName = name.split(' ').first);
      }
    } catch (_) {}
  }

  Future<void> _initLocation() async {
    setState(() => _locationLoading = true);
    try {
      // Check service enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (serviceEnabled && permission != LocationPermission.deniedForever) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
        if (mounted) setState(() => _currentPosition = pos);
        await _fetchNearbyStores(pos.latitude, pos.longitude);
        return;
      }
    } catch (_) {}

    // Fallback: load all stores
    await _refreshStores();
  }

  Future<void> _fetchNearbyStores(double lat, double lng) async {
    try {
      final result = await ApiService.getNearbyStores(lat, lng, 20.0);
      if (mounted && result['success'] == true) {
        final stores = List<Map<String, dynamic>>.from(
          (result['stores'] as List? ?? []).map((s) => Map<String, dynamic>.from(s)),
        );
        setState(() {
          _nearbyStores = stores;
          _popularStores = stores.where((s) => s['is_featured'] == true).toList();
          _filteredStores = stores;
          _isLoading = false;
          _locationLoading = false;
        });
      } else {
        await _refreshStores();
      }
    } catch (_) {
      await _refreshStores();
    }
  }

  Future<void> _refreshStores() async {
    try {
      final result = await ApiService.getStores();
      if (mounted && result['success'] == true) {
        final stores = List<Map<String, dynamic>>.from(
          (result['stores'] as List? ?? []).map((s) => Map<String, dynamic>.from(s)),
        );
        setState(() {
          _nearbyStores = stores;
          _popularStores = stores.where((s) => s['is_featured'] == true).toList();
          _filteredStores = _searchQuery.isEmpty
              ? stores
              : stores.where((s) => s['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase())).toList();
          _isLoading = false;
          _locationLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _isLoading = false; _locationLoading = false; });
    }
  }

  void _onSearch(String q) {
    setState(() {
      _searchQuery = q;
      _filteredStores = q.isEmpty
          ? _nearbyStores
          : _nearbyStores.where((s) => s['name'].toString().toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  void _openStore(Map<String, dynamic> store) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => StoreDetailsScreen(store: store)));
  }

  // ── BUILD ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: _isLoading ? _buildSkeleton() : _buildContent(),
    );
  }

  // ── SKELETON ──────────────────────────────────────────────────
  Widget _buildSkeleton() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              children: List.generate(3, (_) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _shimmerBox(height: 96, radius: 16),
              )),
            ),
          ),
        ),
      ],
    );
  }

  Widget _shimmerBox({required double height, double radius = 8}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  // ── CONTENT ───────────────────────────────────────────────────
  Widget _buildContent() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Header with map graphic and search
        SliverToBoxAdapter(child: _buildHeader()),

        // Find Stores Near You label
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Find Stores Near You',
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _C.textDark,
                  ),
                ),
                if (_locationLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: _C.primary),
                  ),
              ],
            ),
          ),
        ),

        // Store list
        _filteredStores.isEmpty
            ? SliverToBoxAdapter(child: _buildEmptyStores())
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, i < _filteredStores.length - 1 ? 12 : 0),
                    child: _buildStoreListCard(_filteredStores[i]),
                  ),
                  childCount: _filteredStores.length,
                ),
              ),

        // Popular Stores section
        if (_popularStores.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Text(
                'Popular Stores',
                style: GoogleFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _C.textDark,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _popularStores.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => _buildPopularStoreCard(_popularStores[i]),
              ),
            ),
          ),
        ],

        // Explore CTA
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _refreshStores,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.explore_rounded, color: Colors.white),
                label: Text(
                  'Explore Nearby Stores',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  // ── HEADER ────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_C.primary, _C.primaryLight],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _currentPosition != null
                          ? 'Near Your Location'
                          : 'All Stores',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    'Hello, $_userName 👋',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Map placeholder
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(25),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withAlpha(50), width: 1),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Grid lines simulating a map
                  CustomPaint(size: const Size(double.infinity, 110), painter: _MapGridPainter()),
                  // Location pin
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _C.accent,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _C.accent.withAlpha(100), blurRadius: 12, spreadRadius: 2)],
                    ),
                    child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearch,
                  style: GoogleFonts.inter(fontSize: 14, color: _C.textDark),
                  decoration: InputDecoration(
                    hintText: 'Search for stores',
                    hintStyle: GoogleFonts.inter(fontSize: 14, color: _C.textLight),
                    prefixIcon: const Icon(Icons.search_rounded, color: _C.primary, size: 22),
                    suffixIcon: const Icon(Icons.mic_rounded, color: _C.textLight, size: 22),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── STORE LIST CARD ───────────────────────────────────────────
  Widget _buildStoreListCard(Map<String, dynamic> store) {
    final name = store['name']?.toString() ?? 'Store';
    final city = store['city']?.toString() ?? '';
    final address = store['address']?.toString() ?? '';
    final imageUrl = store['image_url']?.toString();
    final logoUrl = store['logo_url']?.toString();
    final distKm = (store['distance_km'] as num?)?.toDouble();
    final isFeatured = store['is_featured'] == true;

    // Category tags from description or city
    final tags = _extractTags(store);

    return GestureDetector(
      onTap: () => _openStore(store),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            // Store logo/image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: (logoUrl?.isNotEmpty == true || imageUrl?.isNotEmpty == true)
                  ? CachedNetworkImage(
                      imageUrl: (logoUrl?.isNotEmpty == true ? logoUrl : imageUrl)!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const Icon(Icons.store_rounded, color: _C.primary, size: 28),
                      errorWidget: (_, __, ___) => const Icon(Icons.store_rounded, color: _C.primary, size: 28),
                    )
                  : const Icon(Icons.store_rounded, color: _C.primary, size: 28),
            ),
            const SizedBox(width: 14),
            // Store info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _C.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isFeatured)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6D00).withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '⭐ Featured',
                            style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: _C.accent),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tags.join(' · '),
                    style: GoogleFonts.inter(fontSize: 12, color: _C.textMid),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (city.isNotEmpty || address.isNotEmpty)
                    Text(
                      city.isNotEmpty ? city : address,
                      style: GoogleFonts.inter(fontSize: 11, color: _C.textLight),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Distance + chevron
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (distKm != null)
                  Text(
                    '${distKm.toStringAsFixed(1)} km',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _C.primary,
                    ),
                  ),
                const Icon(Icons.chevron_right_rounded, color: _C.textLight, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── POPULAR STORE CARD ────────────────────────────────────────
  Widget _buildPopularStoreCard(Map<String, dynamic> store) {
    final name = store['name']?.toString() ?? 'Store';
    final imageUrl = store['image_url']?.toString();

    return GestureDetector(
      onTap: () => _openStore(store),
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8)],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFFEEF2FF),
                        child: const Icon(Icons.storefront_rounded, color: _C.primary, size: 32),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFFEEF2FF),
                        child: const Icon(Icons.storefront_rounded, color: _C.primary, size: 32),
                      ),
                    )
                  : Container(
                      color: const Color(0xFFEEF2FF),
                      child: const Center(child: Icon(Icons.storefront_rounded, color: _C.primary, size: 32)),
                    ),
            ),
            // Name
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Text(
                name,
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: _C.textDark),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── EMPTY STATE ───────────────────────────────────────────────
  Widget _buildEmptyStores() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFEEF2FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.store_mall_directory_rounded, color: _C.primary, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty ? 'No stores found' : 'No stores nearby',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: _C.textDark),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try a different search term'
                : 'We couldn\'t find stores in your area. Try expanding your search.',
            style: GoogleFonts.inter(fontSize: 13, color: _C.textMid),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────
  List<String> _extractTags(Map<String, dynamic> store) {
    final desc = store['description']?.toString() ?? '';
    final city = store['city']?.toString() ?? '';
    final List<String> tags = [];

    // Try to extract meaningful category keywords  
    for (final kw in ['Grocery', 'Groceries', 'Electronics', 'Fashion', 'Food', 'Supermarket', 'Daily Needs', 'Pharmacy']) {
      if (desc.toLowerCase().contains(kw.toLowerCase())) {
        tags.add(kw);
        if (tags.length == 3) break;
      }
    }
    if (tags.isEmpty && city.isNotEmpty) tags.add(city);
    if (tags.isEmpty) tags.add('Retail Store');
    return tags;
  }
}

// ── Map Grid Painter ──────────────────────────────────────────
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(25)
      ..strokeWidth = 1;

    const step = 24.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw "roads"
    final roadPaint = Paint()
      ..color = Colors.white.withAlpha(50)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(size.width * 0.2, 0), Offset(size.width * 0.4, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.55), roadPaint);
    canvas.drawLine(Offset(size.width * 0.6, 0), Offset(size.width * 0.7, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}
