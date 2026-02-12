// ============================================================
// landing_page.dart - SoApp Retail Landing Page  
// ============================================================
// "Scan. Shop. Simplify." - India's First Offline Shopping App
// 
// SECTIONS:
// 1. Navbar with logo + links
// 2. Hero with phone mockup
// 3. How It Works (4 steps)
// 4. Features
// 5. For Retailers
// 6. Founder Quote
// 7. Stats
// 8. Download CTA
// 9. Footer with all links
// ============================================================

import 'dart:math';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/features/customer/auth/signup_screen.dart';
import 'package:soapp/features/customer/auth/login_screen.dart';

// Color Constants
const Color _cyan = Color(0xFF00D4FF);        // Vibrant Cyan
const Color _emerald = Color(0xFF00E676);     // Bright Emerald Green
const Color _purple = Color(0xFF8B5CF6);      // Electric Purple
const Color _dark = Color(0xFF0D0D12);        // Deep Background
const Color _surface = Color(0xFF1A1A24);     // Card Surface
const int _carouselSlideCount = 4;            // Number of carousel slides

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with TickerProviderStateMixin {
  
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _floatController;
  late AnimationController _pulseController;
  
  // Auto-sliding carousel
  late PageController _carouselController;
  Timer? _carouselTimer;
  int _currentCarouselPage = 0;



  // GlobalKeys for scrolling and animations
  final GlobalKey _howItWorksKey = GlobalKey();
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _retailersKey = GlobalKey();
  final GlobalKey _founderKey = GlobalKey();
  final GlobalKey _statsKey = GlobalKey();
  final GlobalKey _downloadKey = GlobalKey();

  // Animation states
  Map<GlobalKey, bool> _sectionVisible = { };

  @override
  void initState() {
    super.initState();
    
    // Initialize section visibility
    _sectionVisible[_howItWorksKey] = false;
    _sectionVisible[_featuresKey] = false;
    _sectionVisible[_retailersKey] = false;
    _sectionVisible[_founderKey] = false;
    _sectionVisible[_statsKey] = false;
    _sectionVisible[_downloadKey] = false;

    _scrollController.addListener(_checkVisibility);

    _floatController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    // Carousel setup with auto-slide
    _carouselController = PageController();
    _startCarouselTimer();
  }
  
  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_carouselController.hasClients) {
        _currentCarouselPage = (_currentCarouselPage + 1) % _carouselSlideCount;
        _carouselController.animateToPage(
          _currentCarouselPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    _carouselController.dispose();
    _carouselTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _dark,
      endDrawer: isMobile ? _buildDrawer() : null,
      body: Stack(
        children: [
          _buildBackground(),
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // NAVBAR
              SliverAppBar(
                floating: true,
                pinned: true,
                backgroundColor: _dark.withValues(alpha: 0.8),
                elevation: 0,
                toolbarHeight: 80,
                shape: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
                flexibleSpace: ClipRRect(
                  child: BackdropFilter(
                    filter: alert_filter(),
                    child: Container(color: Colors.transparent),
                  ),
                ),
                title: _buildNavBar(isMobile),
              ),
              
              // HERO
              SliverToBoxAdapter(child: _buildHero(isMobile)),
              
              // AUTO-SLIDING CAROUSEL
              SliverToBoxAdapter(child: _buildCarousel(isMobile)),
              
              // HOW IT WORKS  
              SliverToBoxAdapter(
                child: _SectionReveal(
                  key: _howItWorksKey,
                  isVisible: _sectionVisible[_howItWorksKey] ?? false,
                  child: _buildHowItWorks(isMobile),
                ),
              ),
              
              // FEATURES
              SliverToBoxAdapter(
                child: _SectionReveal(
                  key: _featuresKey,
                  isVisible: _sectionVisible[_featuresKey] ?? false,
                  delay: const Duration(milliseconds: 200),
                  child: _buildFeatures(isMobile),
                ),
              ),
              
              // FOR RETAILERS
              SliverToBoxAdapter(
                child: _SectionReveal(
                  key: _retailersKey,
                  isVisible: _sectionVisible[_retailersKey] ?? false,
                  child: _buildRetailers(isMobile),
                ),
              ),
              
              // FOUNDER QUOTE
              SliverToBoxAdapter(
                child: _SectionReveal(
                  key: _founderKey,
                  isVisible: _sectionVisible[_founderKey] ?? false,
                  child: _buildFounder(isMobile),
                ),
              ),
              
              // STATS
              SliverToBoxAdapter(
                child: _SectionReveal(
                  key: _statsKey,
                  isVisible: _sectionVisible[_statsKey] ?? false,
                  child: _buildStats(isMobile),
                ),
              ),
              
              // DOWNLOAD CTA
              SliverToBoxAdapter(
                child: _SectionReveal(
                  key: _downloadKey,
                  isVisible: _sectionVisible[_downloadKey] ?? false,
                  child: _buildDownloadCTA(isMobile),
                ),
              ),
              
              // FOOTER
              SliverToBoxAdapter(child: _buildFooter(isMobile)),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BACKGROUND
  // ============================================================
  Widget _buildBackground() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (context, _) {
          return CustomPaint(
            painter: _BgPainter(_floatController.value),
          );
        },
      ),
    );
  }

  // ============================================================
  // NAVBAR - Logo + Links + CTA
  // ============================================================
  Widget _buildNavBar(bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // LOGO
        GestureDetector(
          onTap: () => _scrollController.animateTo(0, duration: const Duration(milliseconds: 800), curve: Curves.easeInOut),
          child: Image.asset('assets/logo.png', height: 42),
        ),
        
        // NAV LINKS (Desktop)
        if (!isMobile)
          Row(
            children: [
              _navLinkWithScroll('How it Works', _howItWorksKey),
              _navLinkWithScroll('Features', _featuresKey),
              _navLinkWithScroll('Retailers', _retailersKey),
              _navLinkWithScroll('About', _founderKey),
            ],
          ),
        
        // CTA & Menu
        Row(
          children: [
            if (!isMobile) ...[
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: const Text('Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              _ctaButton('Sign Up', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()))),
            ] else ...[
              // Contextual Mobile CTA
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _cyan.withValues(alpha: 0.5)),
                  ),
                  child: const Text('Login', style: TextStyle(color: _cyan, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
                onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: _dark,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
        ),
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: _cyan.withValues(alpha: 0.05)),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/logo.png', height: 40),
                    const SizedBox(height: 12),
                    const Text('Premium Shopping', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1)),
                  ],
                ),
              ),
            ),
            _drawerItem('Home', Icons.home_filled, () {
              Navigator.pop(context);
              _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
            }),
            _drawerItem('How it Works', Icons.lightbulb_outline, () {
              Navigator.pop(context);
              _scrollToKey(_howItWorksKey);
            }),
            _drawerItem('Features', Icons.auto_awesome, () {
              Navigator.pop(context);
              _scrollToKey(_featuresKey);
            }),
            _drawerItem('Retailers', Icons.storefront_outlined, () {
              Navigator.pop(context);
              _scrollToKey(_retailersKey);
            }),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: _ctaButton('Get Started 🚀', () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
              }, fullWidth: true),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: _cyan, size: 22),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  // Helper for glass effect blur
  ui.ImageFilter alert_filter() {
    return ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10);
  }

  // Helper for scroll visibility
  void _checkVisibility() {
    if (!mounted) return;
    
    const double offsetThreshold = 100; // Trigger when 100px into view
    final double screenHeight = MediaQuery.of(context).size.height;

    void checkKey(GlobalKey k) {
      final RenderObject? renderObject = k.currentContext?.findRenderObject();
      if (renderObject is RenderBox) {
        final position = renderObject.localToGlobal(Offset.zero);
        if (position.dy < screenHeight - offsetThreshold) {
          if (_sectionVisible[k] != true) {
            setState(() {
              _sectionVisible[k] = true;
            });
          }
        }
      }
    }

    _sectionVisible.keys.forEach(checkKey);
  }

  void _scrollToKey(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.fastOutSlowIn,
        alignment: 0.1, // Leave some space at top (navbar)
      );
    }
  }

  Widget _navLinkWithScroll(String text, GlobalKey key) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextButton(
        onPressed: () => _scrollToKey(key),
        child: Text(text, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _navLink(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextButton(
        onPressed: () {},
        child: Text(text, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
      ),
    );
  }

  // ============================================================
  // HERO SECTION
  // ============================================================
  Widget _buildHero(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 60),
      child: isMobile 
        ? Column(children: [_heroText(isMobile), const SizedBox(height: 40), _heroImage(isMobile)])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _heroText(isMobile)),
              const SizedBox(width: 60),
              Expanded(child: _heroImage(isMobile)),
            ],
          ),
    );
  }

  Widget _heroText(bool isMobile) {
    return Column(
      crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _cyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _cyan.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flash_on, color: _cyan, size: 16),
              const SizedBox(width: 6),
              Text('Shopping just got a glow up ✨', style: TextStyle(color: _cyan, fontWeight: FontWeight.w600, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 30),
        
        // Headline - Clean modern font
        ShaderMask(
          shaderCallback: (b) => LinearGradient(colors: [Colors.white, _cyan]).createShader(b),
          child: Text(
            'Skip the Line.\nScan & Shine.',
            style: TextStyle(
              fontSize: isMobile ? 36 : 56,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.15,
            ),
            textAlign: isMobile ? TextAlign.center : TextAlign.start,
          ),
        ),
        const SizedBox(height: 20),
        
        // Subtext
        Text(
          'Scan products • Pay instantly • Walk out\nNo queues. No waiting. Just shopping.',
          style: TextStyle(fontSize: 17, color: Colors.white60, height: 1.6),
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 36),
        
        // CTAs
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
          children: [
            _ctaButton('Download Free 🚀', () {}),
            _outlineBtn('Watch Demo ▶️', () {}),
          ],
        ),
      ],
    );
  }

  Widget _heroImage(bool isMobile) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, _) {
        return Transform.translate(
          offset: Offset(0, sin(_floatController.value * pi) * 15),
          child: Container(
            constraints: BoxConstraints(maxWidth: 360, maxHeight: 500),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: _cyan.withValues(alpha: 0.2), blurRadius: 60, spreadRadius: 0),
                BoxShadow(color: _emerald.withValues(alpha: 0.1), blurRadius: 80, offset: const Offset(20, 20)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset('assets/phone_mockup.png', fit: BoxFit.contain),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // AUTO-SLIDING CAROUSEL
  // ============================================================
  Widget _buildCarousel(bool isMobile) {
    final slides = [
      _CarouselSlide(
        image: 'assets/carousel1.png',
        title: 'Scan & Go 🛒',
        subtitle: 'Just point your phone at any product tag',
      ),
      _CarouselSlide(
        image: 'assets/carousel2.png',
        title: 'No More Queues 🚀',
        subtitle: 'Walk out like a VIP after shopping',
      ),
      _CarouselSlide(
        image: 'assets/step_scan.png',
        title: 'Smart Shopping 🧠',
        subtitle: 'Track prices, get deals, save money',
      ),
      _CarouselSlide(
        image: 'assets/step_pay.png',
        title: 'Secure Payments 🔒',
        subtitle: 'Bank-grade security for every transaction',
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 60),
      child: Column(
        children: [
          _sectionTag('SEE IT IN ACTION'),
          const SizedBox(height: 16),
          Text('Experience the Future', style: TextStyle(fontSize: isMobile ? 28 : 40, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 40),
          
          // Carousel
          SizedBox(
            height: isMobile ? 300 : 400,
            child: PageView.builder(
              controller: _carouselController,
              onPageChanged: (index) {
                setState(() => _currentCarouselPage = index);
              },
              itemCount: slides.length,
              itemBuilder: (context, index) {
                return _buildCarouselSlide(slides[index], isMobile);
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Dot Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(slides.length, (index) {
              final isActive = index == _currentCarouselPage;
              return GestureDetector(
                onTap: () {
                  _carouselController.animateToPage(index, 
                    duration: const Duration(milliseconds: 400), 
                    curve: Curves.easeOut);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: isActive ? 28 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    gradient: isActive 
                      ? LinearGradient(colors: [_cyan, _emerald])
                      : null,
                    color: isActive ? null : Colors.white24,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselSlide(_CarouselSlide slide, bool isMobile) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: _cyan.withValues(alpha: 0.15), blurRadius: 30),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Image.asset(
              slide.image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_surface, _dark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(Icons.image, color: Colors.white30, size: 60),
                  ),
                );
              },
            ),
            
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            
            // Text Overlay
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slide.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 22 : 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    slide.subtitle,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: isMobile ? 14 : 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HOW IT WORKS
  // ============================================================
  Widget _buildHowItWorks(bool isMobile) {
    final steps = [
      ('1', 'Open App', 'Download & launch', 'assets/step_open.png'),
      ('2', 'Scan Products', 'Point at any tag', 'assets/step_scan.png'),
      ('3', 'Pay Securely', 'Instant checkout', 'assets/step_pay.png'),
      ('4', 'Walk Out', 'Skip the queue', 'assets/step_walkout.png'),
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 80),
      color: _surface.withValues(alpha: 0.5),
      child: Column(
        children: [
          _sectionTag('HOW IT WORKS'),
          const SizedBox(height: 16),
          Text('Easy as 1-2-3-4', style: TextStyle(fontSize: isMobile ? 32 : 44, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 50),
          Wrap(
            spacing: 30,
            runSpacing: 40,
            alignment: WrapAlignment.center,
            children: steps.map((s) => _stepCardWithImage(s.$1, s.$2, s.$3, s.$4, isMobile)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _stepCardWithImage(String num, String title, String desc, String imagePath, bool isMobile) {
    return _HoverScale(
      child: SizedBox(
        width: isMobile ? 150 : 220,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Image container with glow
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  return Container(
                    width: isMobile ? 120 : 160,
                    height: isMobile ? 120 : 160,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _cyan.withValues(alpha: 0.2 + _pulseController.value * 0.1),
                          blurRadius: 25,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback to gradient circle with number if image doesn't load
                          return Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [_cyan, _emerald]),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                num,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              // Step number badge
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_cyan, _emerald]),
                    shape: BoxShape.circle,
                    border: Border.all(color: _dark, width: 2),
                    boxShadow: [BoxShadow(color: _cyan.withValues(alpha: 0.3), blurRadius: 8)],
                  ),
                  child: Center(child: Text(num, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 6),
          Text(desc, style: TextStyle(fontSize: 13, color: Colors.white60), textAlign: TextAlign.center),
        ],
      ),
    ));
  }

  // ============================================================
  // FEATURES
  // ============================================================
  Widget _buildFeatures(bool isMobile) {
    final features = [
      (Icons.flash_on, 'Zero Wait', 'Skip billing queues forever', _cyan),
      (Icons.security, 'Bank-Grade Security', 'Your payments are protected', _emerald),
      (Icons.receipt_long, 'Digital Receipts', 'All receipts in one place', _purple),
      (Icons.local_offer, 'Smart Deals', 'Personalized offers just for you', const Color(0xFFFF6B6B)),
      (Icons.history, 'Track Everything', 'Full purchase history', const Color(0xFFFFE66D)),
      (Icons.store, 'Multi-Store', 'Works at 500+ partner stores', const Color(0xFF4ECDC4)),
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 80),
      child: Column(
        children: [
          _sectionTag('FEATURES'),
          const SizedBox(height: 16),
          Text('Built Different', style: TextStyle(fontSize: isMobile ? 32 : 44, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 50),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: features.map((f) => _featureCard(f.$1, f.$2, f.$3, f.$4, isMobile)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _featureCard(IconData icon, String title, String desc, Color color, bool isMobile) {
    return _HoverScale(
      child: Container(
        width: isMobile ? double.infinity : 350,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(desc, style: TextStyle(fontSize: 13, color: Colors.white60)),
              ],
            ),
          ),
        ],
      ),
    ));
  }

  // ============================================================
  // FOR RETAILERS
  // ============================================================
  Widget _buildRetailers(bool isMobile) {
    final benefits = ['Reduce queues 80%', 'Real-time inventory', 'Customer analytics', 'Anti-theft built-in', 'Boost sales 2x', 'Happy customers'];
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 80),
      color: _surface.withValues(alpha: 0.5),
      child: Column(
        children: [
          _sectionTag('FOR RETAILERS'),
          const SizedBox(height: 16),
          ShaderMask(
            shaderCallback: (b) => LinearGradient(colors: [_cyan, _emerald]).createShader(b),
            child: Text('Level Up Your Store', style: TextStyle(fontSize: isMobile ? 32 : 44, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(height: 40),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: benefits.map((b) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: _emerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: _emerald.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: _emerald, size: 18),
                  const SizedBox(width: 8),
                  Text(b, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                ],
              ),
            )).toList(),
          ),
          const SizedBox(height: 40),
          _ctaButton('Partner With Us 🤝', () {}),
        ],
      ),
    );
  }

  // ============================================================
  // FOUNDER QUOTE
  // ============================================================
  Widget _buildFounder(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 80),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 30 : 50),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [_surface, _surface.withValues(alpha: 0.5)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _cyan.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(Icons.format_quote, color: _cyan, size: 40),
            const SizedBox(height: 20),
            Text(
              '"Shopping should be fun, not frustrating. We built SoApp to kill waiting lines forever. Just scan, pay, and bounce."',
              style: TextStyle(fontSize: isMobile ? 18 : 22, color: Colors.white, fontStyle: FontStyle.italic, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [_cyan, _emerald])),
                  child: const Center(child: Text('SP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Soumya Ranjan Panda', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Founder & CEO', style: TextStyle(color: _cyan, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STATS
  // ============================================================
  Widget _buildStats(bool isMobile) {
    final stats = [('500+', 'Partner Stores'), ('1M+', 'Transactions'), ('99.9%', 'Uptime'), ('<3s', 'Checkout')];
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 80, vertical: 60),
      color: _surface.withValues(alpha: 0.5),
      child: Wrap(
        spacing: 40,
        runSpacing: 30,
        alignment: WrapAlignment.center,
        children: stats.map((s) => SizedBox(
          width: isMobile ? 130 : 180,
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (b) => LinearGradient(colors: [_cyan, _emerald]).createShader(b),
                child: Text(s.$1, style: TextStyle(fontSize: isMobile ? 36 : 48, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 6),
              Text(s.$2, style: TextStyle(color: Colors.white60, fontSize: 14)),
            ],
          ),
        )).toList(),
      ),
    );
  }

  // ============================================================
  // DOWNLOAD CTA
  // ============================================================
  Widget _buildDownloadCTA(bool isMobile) {
    return Container(
      margin: EdgeInsets.all(isMobile ? 20 : 80),
      padding: EdgeInsets.all(isMobile ? 40 : 60),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [_cyan, _emerald]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text('Ready to Shop Smarter?', style: TextStyle(fontSize: isMobile ? 28 : 40, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Text('Download free. No ads. No hidden fees.', style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 30),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              _storeBtn('App Store', Icons.apple),
              _storeBtn('Play Store', Icons.android),
            ],
          ),
        ],
      ),
    );
  }

  Widget _storeBtn(String name, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Get it on', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER - Professional Clean Design
  // ============================================================
  Widget _buildFooter(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 100, vertical: 60),
      decoration: BoxDecoration(
        color: const Color(0xFF06060A),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Column(
        children: [
          // Top Section: Logo + Links
          isMobile ? _footerMobile() : _footerDesktop(),
          
          const SizedBox(height: 50),
          
          // Divider
          Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),
          
          const SizedBox(height: 24),
          
          // Bottom Bar: Copyright + Social
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '© 2025 SoApp. All rights reserved.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 13),
              ),
              Row(
                children: [
                  _socialIcon(Icons.language),
                  const SizedBox(width: 12),
                  _socialIcon(Icons.alternate_email),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footerDesktop() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo + Tagline
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset('assets/logo.png', height: 44),
              const SizedBox(height: 16),
              Text(
                'Scan. Shop. Simplify.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 15),
              ),
              const SizedBox(height: 12),
              Text(
                'The future of retail shopping.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
              ),
            ],
          ),
        ),
        
        // Links Grid
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _footerColumn('Product', ['Features', 'Pricing', 'Download']),
              _footerColumn('Company', ['About', 'Careers', 'Contact']),
              _footerColumn('Legal', ['Privacy', 'Terms']),
            ],
          ),
        ),
      ],
    );
  }

  Widget _footerMobile() {
    return Column(
      children: [
        // Logo
        Image.asset('assets/logo.png', height: 50),
        const SizedBox(height: 16),
        Text('Scan. Shop. Simplify.', style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
        const SizedBox(height: 32),
        
        // Links in row
        Wrap(
          spacing: 24,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _footerLink('Features'),
            _footerLink('Pricing'),
            _footerLink('About'),
            _footerLink('Privacy'),
            _footerLink('Terms'),
          ],
        ),
      ],
    );
  }

  Widget _footerColumn(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 16),
        ...links.map((link) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _footerLink(link),
        )),
      ],
    );
  }

  Widget _footerLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        text,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 14),
      ),
    );
  }

  Widget _socialIcon(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.white.withValues(alpha: 0.4), size: 18),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================
  Widget _sectionTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: _cyan.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(color: _cyan, fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 1.5)),
    );
  }

  Widget _ctaButton(String text, VoidCallback onTap, {bool fullWidth = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: fullWidth ? double.infinity : null,
        alignment: fullWidth ? Alignment.center : null,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [_cyan, const Color(0xFF00B4D8)]),  // Cyan-blue gradient
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: _cyan.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
      ),
    );
  }

  Widget _outlineBtn(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _cyan, width: 2),
        ),
        child: Text(text, style: TextStyle(color: _cyan, fontWeight: FontWeight.bold, fontSize: 15)),
      ),
    );
  }
}

// ============================================================
// ANIMATION HELPERS
// ============================================================
class _SectionReveal extends StatelessWidget {
  final Widget child;
  final bool isVisible;
  final Duration delay;

  const _SectionReveal({
    Key? key,
    required this.child,
    required this.isVisible,
    this.delay = Duration.zero,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      padding: isVisible ? EdgeInsets.zero : const EdgeInsets.only(top: 100),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOut,
        opacity: isVisible ? 1.0 : 0.0,
        child: child,
      ),
    );
  }
}

class _HoverScale extends StatefulWidget {
  final Widget child;
  const _HoverScale({required this.child});

  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ============================================================
// BACKGROUND PAINTER
// ============================================================
class _BgPainter extends CustomPainter {
  final double anim;
  _BgPainter(this.anim);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;
    
    // Primary Purple glow (top-right)
    p.shader = RadialGradient(colors: [const Color(0xFF8B5CF6).withValues(alpha: 0.12), const Color(0xFF8B5CF6).withValues(alpha: 0)])
      .createShader(Rect.fromCircle(center: Offset(size.width * 0.85, size.height * 0.1), radius: 350));
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.1), 350, p);
    
    // Cyan accent glow (left)
    p.shader = RadialGradient(colors: [const Color(0xFF00D4FF).withValues(alpha: 0.08), const Color(0xFF00D4FF).withValues(alpha: 0)])
      .createShader(Rect.fromCircle(center: Offset(size.width * 0.1, size.height * 0.5), radius: 400));
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.5), 400, p);
  }

  @override
  bool shouldRepaint(covariant _BgPainter old) => false;
}

// ============================================================
// DATA CLASSES
// ============================================================
class _CarouselSlide {
  final String image;
  final String title;
  final String subtitle;
  _CarouselSlide({required this.image, required this.title, required this.subtitle});
}
