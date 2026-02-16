// ============================================================
// auth_storage.dart - Token Storage Service
// ============================================================
// This file handles storing and retrieving the JWT token.
// The token is stored locally on the device using SharedPreferences.
// ============================================================

import 'package:shared_preferences/shared_preferences.dart';

/// AuthStorage - Manages JWT token storage
/// 
/// Uses SharedPreferences to store the token securely on device.
/// The token is needed for all authenticated API calls.
class AuthStorage {
  // Key used to store the token in SharedPreferences
  static const String _tokenKey = 'auth_token';
  
  // ============================================================
  // SAVE TOKEN
  // ============================================================
  /// Saves the JWT token to device storage
  /// Call this after successful login or registration
  /// 
  /// Example:
  /// ```dart
  /// await AuthStorage.saveToken('eyJhbGci...');
  /// ```
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }
  
  // ============================================================
  // GET TOKEN
  // ============================================================
  /// Retrieves the saved JWT token
  /// Returns null if no token is saved (user not logged in)
  /// 
  /// Example:
  /// ```dart
  /// String? token = await AuthStorage.getToken();
  /// if (token != null) {
  ///   // User is logged in
  /// }
  /// ```
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
  
  // ============================================================
  // CLEAR TOKEN (LOGOUT)
  // ============================================================
  /// Removes the token from storage (logout)
  /// Call this when user logs out
  /// 
  /// Example:
  /// ```dart
  /// await AuthStorage.clearToken();
  /// // Navigate to login screen
  /// ```
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Alias for clearToken to fix compilation error
  static Future<void> clearSession() => clearToken();
  
  // ============================================================
  // CHECK IF LOGGED IN
  // ============================================================
  /// Quick check if user has a saved token
  /// 
  /// Example:
  /// ```dart
  /// bool loggedIn = await AuthStorage.isLoggedIn();
  /// ```
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
