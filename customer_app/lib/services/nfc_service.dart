// ============================================================
// nfc_service.dart - NFC Hardware Service
// ============================================================
// Handles real NFC tag reading using nfc_manager package.
// Provides fallback for unsupported platforms (Web).
// ============================================================

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:nfc_manager/nfc_manager.dart';

/// NFC Service - Manages hardware NFC reading
/// 
/// Usage:
/// ```dart
/// // Check if NFC is available
/// bool available = await NfcService.isAvailable();
/// 
/// // Start reading NFC tags
/// NfcService.startSession(
///   onTagRead: (tagId) {
///     print('Tag scanned: $tagId');
///   },
///   onError: (error) {
///     print('Error: $error');
///   },
/// );
/// 
/// // Stop reading
/// NfcService.stopSession();
/// ```
class NfcService {
  static bool _isSessionActive = false;
  
  /// Check if NFC is available on this device
  static Future<bool> isAvailable() async {
    // NFC not supported on web
    if (kIsWeb) return false;
    
    try {
      return await NfcManager.instance.isAvailable();
    } catch (e) {
      return false;
    }
  }
  
  /// Check if we're on a platform that supports NFC
  static bool get isPlatformSupported {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid;
  }
  
  /// Start an NFC reading session
  /// 
  /// [onTagRead] - Called when a tag is successfully read with the tag UID
  /// [onError] - Called when an error occurs
  static Future<void> startSession({
    required Function(String tagId) onTagRead,
    required Function(String error) onError,
  }) async {
    if (_isSessionActive) {
      await stopSession();
    }
    
    // Check platform support
    if (!isPlatformSupported) {
      onError('NFC is not supported on this platform');
      return;
    }
    
    // Check NFC availability
    bool isAvail = await isAvailable();
    if (!isAvail) {
      onError('NFC is not available on this device. Please enable NFC in settings.');
      return;
    }
    
    try {
      _isSessionActive = true;
      
      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,  // Most common for Android (NFC-A, NFC-B)
          NfcPollingOption.iso15693,  // NFC-V tags
          NfcPollingOption.iso18092,  // FeliCa (NFC-F)
        },
        onDiscovered: (NfcTag tag) async {
          try {
            // Extract the tag UID
            String? tagId = _extractTagId(tag);
            
            if (tagId != null) {
              onTagRead(tagId);
            } else {
              onError('Could not read tag ID');
            }
          } catch (e) {
            onError('Error reading tag: $e');
          }
        },
      );
    } catch (e) {
      _isSessionActive = false;
      onError('Failed to start NFC session: $e');
    }
  }
  
  /// Stop the NFC reading session
  static Future<void> stopSession() async {
    if (!_isSessionActive) return;
    
    try {
      await NfcManager.instance.stopSession();
      _isSessionActive = false;
    } catch (e) {
      // Session might already be stopped
      _isSessionActive = false;
    }
  }
  
  /// Extract tag ID from different NFC tag types
  static String? _extractTagId(NfcTag tag) {
    // nfc_manager 4.x: tag.data is Object, need to cast properly
    final data = tag.data;
    
    if (data is! Map<String, dynamic>) {
      return null;
    }
    
    // Try common NFC tag types
    final tagTypes = ['nfca', 'nfcb', 'nfcf', 'nfcv', 'ndef', 'mifare'];
    
    for (final type in tagTypes) {
      if (data.containsKey(type)) {
        final tagData = data[type];
        if (tagData is Map<String, dynamic>) {
          // Try to get identifier
          final identifier = tagData['identifier'];
          if (identifier is List) {
            return _bytesToHex(identifier.cast<int>());
          }
        }
      }
    }
    
    // Fallback: search all keys for identifier
    for (final entry in data.entries) {
      if (entry.value is Map<String, dynamic>) {
        final map = entry.value as Map<String, dynamic>;
        if (map.containsKey('identifier')) {
          final identifier = map['identifier'];
          if (identifier is List) {
            return _bytesToHex(identifier.cast<int>());
          }
        }
      }
    }
    
    return null;
  }
  
  /// Convert bytes to hex string (standard tag ID format)
  static String _bytesToHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
  }
  
  /// Check if session is currently active
  static bool get isSessionActive => _isSessionActive;
}
