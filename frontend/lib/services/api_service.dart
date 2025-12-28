// ============================================================
// api_service.dart - API Service
// ============================================================
// This file handles all communication with the backend.
// It contains simple functions for register, login, etc.
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_storage.dart';

/// ApiService - Handles all backend API calls
/// 
/// Usage:
/// ```dart
/// // Register a new user
/// final result = await ApiService.register(
///   email: 'user@example.com',
///   password: 'password123',
///   fullName: 'John Doe',
/// );
/// 
/// if (result['success']) {
///   // Registration successful!
/// } else {
///   // Show error: result['message']
/// }
/// ```
class ApiService {
  
  // ============================================================
  // REGISTER - Create new account
  // ============================================================
  /// Creates a new user account
  /// 
  /// Required: email, password
  /// Optional: fullName, phone
  /// 
  /// Returns: { success: bool, message: String, token?: String }
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) async {
    try {
      // Build the request body
      final body = {
        'email': email,
        'password': password,
      };
      
      // Add optional fields only if provided
      if (fullName != null && fullName.isNotEmpty) {
        body['full_name'] = fullName;
      }
      if (phone != null && phone.isNotEmpty) {
        body['phone'] = phone;
      }
      
      // Make the API call
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.register}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      
      // Parse the response
      final data = jsonDecode(response.body);
      
      // Check if successful (status code 200 or 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Save the token
        if (data['access_token'] != null) {
          await AuthStorage.saveToken(data['access_token']);
        }
        
        return {
          'success': true,
          'message': 'Account created successfully!',
          'token': data['access_token'],
        };
      } else {
        // Registration failed
        return {
          'success': false,
          'message': data['detail'] ?? 'Registration failed. Please try again.',
        };
      }
    } catch (e) {
      // Network error or other exception
      return {
        'success': false,
        'message': 'Connection error. Please check your internet.',
      };
    }
  }
  
  // ============================================================
  // LOGIN - Sign in to existing account
  // ============================================================
  /// Logs in an existing user
  /// 
  /// Required: email, password
  /// 
  /// Returns: { success: bool, message: String, token?: String }
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Make the API call
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      
      // Parse the response
      final data = jsonDecode(response.body);
      
      // Check if successful
      if (response.statusCode == 200) {
        // Save the token
        if (data['access_token'] != null) {
          await AuthStorage.saveToken(data['access_token']);
        }
        
        return {
          'success': true,
          'message': 'Login successful!',
          'token': data['access_token'],
        };
      } else {
        // Login failed
        return {
          'success': false,
          'message': data['detail'] ?? 'Invalid email or password.',
        };
      }
    } catch (e) {
      // Network error
      return {
        'success': false,
        'message': 'Connection error. Please check your internet.',
      };
    }
  }
  
  // ============================================================
  // LOGOUT - Clear token
  // ============================================================
  /// Logs out the current user by clearing the saved token
  static Future<void> logout() async {
    await AuthStorage.clearToken();
  }
  
  // ============================================================
  // GET CURRENT USER
  // ============================================================
  /// Fetches the current logged-in user's details
  /// 
  /// Returns: { success: bool, user?: Map, message?: String }
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      // Get the saved token
      final token = await AuthStorage.getToken();
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Not logged in',
        };
      }
      
      // Make the API call with auth header
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.currentUser}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch user',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error',
      };
    }
  }
}
