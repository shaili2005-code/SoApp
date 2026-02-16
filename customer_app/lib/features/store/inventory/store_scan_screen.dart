import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soapp/services/nfc_service.dart';
import 'package:soapp/utils/theme.dart';

class StoreScanScreen extends StatefulWidget {
  const StoreScanScreen({super.key});

  @override
  State<StoreScanScreen> createState() => _StoreScanScreenState();
}

class _StoreScanScreenState extends State<StoreScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isScanning = false;
  bool _nfcAvailable = false;
  bool _useSimulation = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkNfcAvailability();
    
    // Auto-start scanning on entry
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScan());
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<void> _checkNfcAvailability() async {
    if (kIsWeb) {
      setState(() => _useSimulation = true);
      return;
    }
    
    final available = await NfcService.isAvailable();
    setState(() {
      _nfcAvailable = available;
      _useSimulation = !available;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    NfcService.stopSession();
    super.dispose();
  }

  Future<void> _startScan() async {
    if (_isScanning) return;

    setState(() => _isScanning = true);

    if (_useSimulation) {
      _simulateScan();
    } else {
      await NfcService.startSession(
        onTagRead: (tagId) {
          HapticFeedback.mediumImpact();
          _returnResult({'nfc_tag_id': tagId});
        },
        onError: (error) {
          setState(() => _isScanning = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red),
          );
        },
      );
    }
  }

  Future<void> _simulateScan() async {
    // Simulate finding a tag or barcode after 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final random = Random();
    final isNfc = random.nextBool();
    
    HapticFeedback.mediumImpact();
    
    if (isNfc) {
      _returnResult({'nfc_tag_id': 'nfc_${random.nextInt(10000)}'});
    } else {
      _returnResult({'barcode': 'bar_${random.nextInt(10000)}'});
    }
  }

  void _returnResult(Map<String, dynamic> result) {
    if (!mounted) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Camera Placeholder
          Center(
             child: Column(
               mainAxisAlignment: MainAxisAlignment.center,
               children: [
                 Icon(
                   _useSimulation ? Icons.qr_code_scanner : Icons.nfc_rounded, 
                   size: 80, 
                   color: Colors.white.withOpacity(0.3)
                 ),
                 const SizedBox(height: 16),
                 Text(
                   _isScanning ? 'Scanning...' : 'Ready',
                   style: const TextStyle(color: Colors.white70, fontSize: 16),
                 ),
                 if (_useSimulation)
                   const Padding(
                     padding: EdgeInsets.only(top: 8),
                     child: Text('(Simulating Scan)', style: TextStyle(color: Colors.amber, fontSize: 12)),
                   ),
               ],
             ),
          ),
          
          // 2. Scan Frame
          Center(child: _buildScanFrame()),

          // 3. Top Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topLeft,
                child: CircleAvatar(
                   backgroundColor: Colors.black45,
                   child: IconButton(
                     icon: const Icon(Icons.close, color: Colors.white),
                     onPressed: () => Navigator.pop(context),
                   ),
                 ),
              ),
            ),
          ),
          
          // 4. Manual Trigger (for testing simulation mainly, or if NFC fails)
           if (_useSimulation)
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: TextButton(
                  onPressed: _simulateScan,
                  child: const Text('Tap to Simulate Scan', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScanFrame() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isScanning ? _pulseAnimation.value : 1.0,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Stack(
               children: [
                 // Corner accents
                 Positioned(top: -2, left: -2, child: _corner()),
                 Positioned(top: -2, right: -2, child: RotatedBox(quarterTurns: 1, child: _corner())),
                 Positioned(bottom: -2, left: -2, child: RotatedBox(quarterTurns: 3, child: _corner())),
                 Positioned(bottom: -2, right: -2, child: RotatedBox(quarterTurns: 2, child: _corner())),
               ],
            ),
          ),
        );
      },
    );
  }

  Widget _corner() {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white, width: 4),
          left: BorderSide(color: Colors.white, width: 4),
        ),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(4)), 
      ),
    );
  }
}
