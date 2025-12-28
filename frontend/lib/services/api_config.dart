// ============================================================
// api_config.dart - API Configuration
// ============================================================
// This file contains all the configuration for connecting to
// the backend server. Change baseUrl when deploying to production.
// ============================================================

/// API Configuration class
/// Contains the base URL and all endpoint paths
class ApiConfig {
  // ============================================================
  // BASE URL - Change this for different environments
  // ============================================================
  
/// Development: Your local machine
  /// For iOS simulator: use 'http://localhost:8000'
  /// For Android emulator: use 'http://10.0.2.2:8000'
  /// For real device: use your computer's IP like 'http://192.168.1.x:8000'
  /// For web: use 'http://localhost:8000'
  static String get baseUrl {
    // Web and iOS simulator work with localhost
    // Android emulator needs 10.0.2.2
    // For now, default to localhost (works for Chrome and iOS)
    return 'http://localhost:8000';
  }
  
  // ============================================================
  // API ENDPOINTS
  // ============================================================
  // The "v1" in the path is API versioning - industry standard
  // It allows adding v2 later without breaking existing apps
  // ============================================================
  
  /// Authentication endpoints
  static const String register = '/api/v1/auth/register';
  static const String login = '/api/v1/auth/login';
  static const String logout = '/api/v1/auth/logout';
  
  /// User endpoints
  static const String currentUser = '/api/v1/users/me';
  
  /// Profile endpoints
  static const String myProfile = '/api/v1/profiles/me';
  static const String createProfile = '/api/v1/profiles/';
  
  /// NFC Tag endpoints
  static const String tags = '/api/v1/tags/';
  
  /// Scan endpoints (core NFC functionality)
  static const String scan = '/api/v1/scan/';
  static const String scanConnect = '/api/v1/scan/connect';
  static const String connections = '/api/v1/scan/connections';
}
