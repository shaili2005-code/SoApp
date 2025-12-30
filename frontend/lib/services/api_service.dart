// ============================================================
// api_service.dart - API Service
// ============================================================
// This file handles all communication with the backend.
// It contains simple functions for register, login, etc.
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:soapp/services/api_config.dart';
import 'package:soapp/services/auth_storage.dart';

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
  
  // Helper method to get auth headers
  static Future<Map<String, String>> _getAuthHeaders() async {
    final token = await AuthStorage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  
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
  
  // ============================================================
  // PRODUCTS - Retail M-Commerce
  // ============================================================
  
  /// Get list of products with optional filters
  static Future<Map<String, dynamic>> getProducts({
    String? category,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'offset': offset.toString(),
      };
      if (category != null) queryParams['category'] = category;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.products}')
          .replace(queryParameters: queryParams);
      
      final response = await http.get(uri, headers: await _getAuthHeaders());
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'products': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch products',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Scan a product by NFC tag ID or barcode
  static Future<Map<String, dynamic>> scanProduct({
    String? tagId,
    String? barcode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productScan}'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({
          if (tagId != null) 'tag_id': tagId,
          if (barcode != null) 'barcode': barcode,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'product': data};
      } else {
        return {'success': false, 'message': data['detail'] ?? 'Product not found'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Get product categories
  static Future<Map<String, dynamic>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productCategories}'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'categories': jsonDecode(response.body)['categories']};
      }
      return {'success': false, 'message': 'Failed to fetch categories'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  // ============================================================
  // CART - Shopping Cart Management
  // ============================================================
  
  /// Get the current user's cart
  static Future<Map<String, dynamic>> getCart() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cart}'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'cart': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to fetch cart'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Add product to cart
  static Future<Map<String, dynamic>> addToCart({
    String? productId,
    String? nfcTagId,
    String? barcode,
    int quantity = 1,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartAdd}'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({
          if (productId != null) 'product_id': productId,
          if (nfcTagId != null) 'nfc_tag_id': nfcTagId,
          if (barcode != null) 'barcode': barcode,
          'quantity': quantity,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'item': data};
      }
      return {'success': false, 'message': data['detail'] ?? 'Failed to add to cart'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Update cart item quantity
  static Future<Map<String, dynamic>> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartUpdate}/$itemId'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({'quantity': quantity}),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'item': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to update cart'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Remove item from cart
  static Future<Map<String, dynamic>> removeFromCart(String itemId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartRemove}/$itemId'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true};
      }
      return {'success': false, 'message': 'Failed to remove item'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Clear entire cart
  static Future<Map<String, dynamic>> clearCart() async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartClear}'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true};
      }
      return {'success': false, 'message': 'Failed to clear cart'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  // ============================================================
  // ORDERS - Checkout & History
  // ============================================================
  
  /// Process checkout
  static Future<Map<String, dynamic>> checkout({
    required String paymentMethod,
    String? storeId,
    String? storeName,
    String? notes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.checkout}'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({
          'payment_method': paymentMethod,
          if (storeId != null) 'store_id': storeId,
          if (storeName != null) 'store_name': storeName,
          if (notes != null) 'notes': notes,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'order': data['order'], 'message': data['message']};
      }
      return {'success': false, 'message': data['detail'] ?? 'Checkout failed'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Get order history
  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'orders': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to fetch orders'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Get order details
  static Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.orders}$orderId'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'order': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Order not found'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  // ============================================================
  // STORES - Store Locations
  // ============================================================
  
  /// Get list of stores
  static Future<Map<String, dynamic>> getStores({
    String? city,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (city != null) queryParams['city'] = city;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.stores}')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: await _getAuthHeaders());
      
      if (response.statusCode == 200) {
        return {'success': true, 'stores': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to fetch stores'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Get nearby stores
  static Future<Map<String, dynamic>> getNearbyStores({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storesNearby}'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
          'radius_km': radiusKm,
        }),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'stores': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to fetch nearby stores'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  /// Get featured stores
  static Future<Map<String, dynamic>> getFeaturedStores() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storesFeatured}'),
        headers: await _getAuthHeaders(),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'stores': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to fetch featured stores'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  // ============================================================
  // PROFILE - User Profile Management
  // ============================================================
  
  /// Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
    String? avatarUrl,
    String? address,
    String? city,
    String? zipCode,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['full_name'] = fullName;
      if (phone != null) body['phone'] = phone;
      if (avatarUrl != null) body['avatar_url'] = avatarUrl;
      if (address != null) body['address'] = address;
      if (city != null) body['city'] = city;
      if (zipCode != null) body['zip_code'] = zipCode;
      
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/users/me'),
        headers: await _getAuthHeaders(),
        body: jsonEncode(body),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'user': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to update profile'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
}

