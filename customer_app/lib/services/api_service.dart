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
    String role = 'customer',
    String? storeName,
    String? storeAddress,
  }) async {
    try {
      // Build the request body
      final body = {
        'email': email,
        'password': password,
        'role': role,
      };
      
      // Add optional fields only if provided
      if (fullName != null && fullName.isNotEmpty) {
        body['full_name'] = fullName;
      }
      if (phone != null && phone.isNotEmpty) {
        body['phone'] = phone;
      }
      // Store registration fields
      if (role == 'store') {
        if (storeName != null && storeName.isNotEmpty) {
          body['store_name'] = storeName;
        }
        if (storeAddress != null && storeAddress.isNotEmpty) {
          body['store_address'] = storeAddress;
        }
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

  /// Upload avatar image
  static Future<Map<String, dynamic>> uploadAvatar(List<int> imageBytes, String filename) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/users/me/avatar');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers.addAll(await _getAuthHeaders());
      
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: filename,
        ),
      );
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return {'success': true, 'user': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to upload image'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }  
  // ============================================================
  // PRODUCTS - Retail M-Commerce
  // ============================================================
  
  /// Get list of products with optional filters
  static Future<Map<String, dynamic>> getProducts({
    String? category,
    String? search,
    String? storeId,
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
      if (storeId != null) queryParams['store_id'] = storeId;
      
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

  /// Get categories for a specific store
  static Future<Map<String, dynamic>> getStoreCategories(String storeId) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productCategoriesByStore}')
          .replace(queryParameters: {'store_id': storeId});
      final response = await http.get(uri, headers: await _getAuthHeaders());

      if (response.statusCode == 200) {
        return {'success': true, 'categories': jsonDecode(response.body)['categories']};
      }
      return {'success': false, 'message': 'Failed to fetch store categories'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get customer dashboard stats (total orders, total spent, etc.)
  static Future<Map<String, dynamic>> getCustomerDashboard() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.customerDashboard}'),
        headers: await _getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to load dashboard'};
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
        return {
          'success': true,
          'order': data['order'],
          'receipt': data['receipt'],
          'message': data['message'],
        };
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

  /// Get receipt (full order details) for Activity History screen
  static Future<Map<String, dynamic>> getReceipt(String orderId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/orders/receipt/$orderId'),
        headers: await _getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'receipt': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Receipt not found'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Verify a receipt by order number — used by exit gate QR scan
  static Future<Map<String, dynamic>> verifyReceipt(String orderNumber) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/receipts/verify-receipt/$orderNumber'),
        headers: {'Content-Type': 'application/json'},  // No auth — public endpoint
      );
      if (response.statusCode == 200) {
        return {'success': true, ...jsonDecode(response.body) as Map<String, dynamic>};
      }
      return {'success': false, 'valid': false, 'reason': 'Could not verify'};
    } catch (e) {
      return {'success': false, 'valid': false, 'reason': 'Connection error'};
    }
  }

  /// Upload product image (multipart/form-data)
  static Future<Map<String, dynamic>> uploadProductImage(
    String productId,
    List<int> imageBytes,
    String filename,
  ) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/store/products/$productId/image');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(await _getAuthHeaders());
      request.files.add(http.MultipartFile.fromBytes('file', imageBytes, filename: filename));
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'image_url': data['image_url']};
      }
      return {'success': false, 'message': 'Failed to upload image'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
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
  /// Get nearby stores — supports both named and positional params
  static Future<Map<String, dynamic>> getNearbyStores(
    double latitude,
    double longitude,
    double radiusKm,
  ) async {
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
        final body = jsonDecode(response.body);
        // API may return a list directly or {stores: [...]} 
        final stores = body is List ? body : (body['stores'] ?? body);
        return {'success': true, 'stores': stores};
      }
      return {'success': false, 'message': 'Failed to fetch nearby stores'};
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
      
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/users/me'),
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

  // ============================================================
  // ADMIN API METHODS
  // ============================================================

  /// Get admin dashboard stats
  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stats'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to load stats'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get all users (admin only)
  static Future<Map<String, dynamic>> getAdminUsers() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/users'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'users': data['users'] ?? []};
      }
      return {'success': false, 'message': 'Failed to load users'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get all stores with filters (admin only)
  static Future<Map<String, dynamic>> getAdminStores({
    String? statusFilter,
    String? category,
    String? search,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (statusFilter != null) queryParams['status_filter'] = statusFilter;
      if (category != null) queryParams['category'] = category;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stores')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'stores': data['stores'] ?? [],
          'total': data['total'] ?? 0,
          'approved_count': data['approved_count'] ?? 0,
          'pending_count': data['pending_count'] ?? 0,
        };
      }
      return {'success': false, 'message': 'Failed to load stores'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get all orders with optional filters (admin only)
  static Future<Map<String, dynamic>> getAdminOrders({
    String? statusFilter,
    String? search,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (statusFilter != null) queryParams['status_filter'] = statusFilter;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/orders')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'orders': data['orders'] ?? [], 'total': data['total'] ?? 0};
      }
      return {'success': false, 'message': 'Failed to load orders'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Approve a store (admin only)
  static Future<Map<String, dynamic>> approveStore(String storeId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stores/$storeId/approve'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Store approved'};
      }
      return {'success': false, 'message': 'Failed to approve store'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Reject a store (admin only)
  static Future<Map<String, dynamic>> rejectStore(String storeId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stores/$storeId/reject'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Store rejected'};
      }
      return {'success': false, 'message': 'Failed to reject store'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get dashboard stats (admin only)
  static Future<Map<String, dynamic>> getAdminDashboardStats() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/dashboard/stats'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to load stats'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get recent activities (admin only)
  static Future<Map<String, dynamic>> getAdminActivities() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/dashboard/activities'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'activities': data['activities'] ?? []};
      }
      return {'success': false, 'message': 'Failed to load activities'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get all customers (admin only)
  static Future<Map<String, dynamic>> getAdminCustomers({
    String? statusFilter,
    String? search,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (statusFilter != null) queryParams['status_filter'] = statusFilter;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/customers')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'customers': data['customers'] ?? [], 'total': data['total'] ?? 0};
      }
      return {'success': false, 'message': 'Failed to load customers'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  // ============================================================
  // STORE API METHODS
  // ============================================================

  /// Get store dashboard stats
  static Future<Map<String, dynamic>> getStoreDashboardStats() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeDashboard}'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to load store stats'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get full store profile for the logged-in store owner
  static Future<Map<String, dynamic>> getStoreProfile() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeProfile}'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Store not found'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Update store profile
  static Future<Map<String, dynamic>> updateStoreProfile(Map<String, dynamic> updates) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeProfile}'),
        headers: headers,
        body: jsonEncode(updates),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }


  /// Get store products
  static Future<Map<String, dynamic>> getStoreProducts({
    String? search,
    String? category,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (search != null) queryParams['search'] = search;
      if (category != null) queryParams['category'] = category;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/store/products')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
          
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'products': data['products'] ?? [], 'total': data['total'] ?? 0};
      }
      return {'success': false, 'message': 'Failed to load products'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Create new store product
  static Future<Map<String, dynamic>> createStoreProduct(Map<String, dynamic> productData) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/store/products/'),
        headers: headers,
        body: jsonEncode(productData),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'product': data['product'], 'message': data['message']};
      }
      return {'success': false, 'message': data['detail'] ?? 'Failed to create product'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Update store product
  static Future<Map<String, dynamic>> updateStoreProduct(String productId, Map<String, dynamic> productData) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/store/products/$productId'),
        headers: headers,
        body: jsonEncode(productData),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'product': data['product'], 'message': data['message']};
      }
      return {'success': false, 'message': data['detail'] ?? 'Failed to update product'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
  
  // Wrapper for AddEditProductSheet compatibility
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required double price,
    required int stockQuantity,
    required String sku,
    String? category,
    String? description,
    String? barcode,
    String? nfcTagId,
  }) async {
    return createStoreProduct({
      'name': name,
      'price': price,
      'stock_quantity': stockQuantity,
      'sku': sku,
      'category': category,
      'description': description,
      'barcode': barcode,
      'nfc_tag_id': nfcTagId,
    });
  }

  // Wrapper for AddEditProductSheet compatibility
  static Future<Map<String, dynamic>> updateProduct({
    required dynamic productId,
    String? name,
    double? price,
    int? stockQuantity,
    String? sku,
    String? category,
    String? description,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (price != null) data['price'] = price;
    if (stockQuantity != null) data['stock_quantity'] = stockQuantity;
    if (sku != null) data['sku'] = sku;
    if (category != null) data['category'] = category;
    if (description != null) data['description'] = description;
    
    return updateStoreProduct(productId.toString(), data);
  }



  /// Get pending stores (admin only)
  static Future<Map<String, dynamic>> getAdminPendingStores({
    String? category,
    String? search,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (category != null) queryParams['category'] = category;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stores/pending')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'stores': data['stores'] ?? [], 'pending_count': data['pending_count'] ?? 0};
      }
      return {'success': false, 'message': 'Failed to load pending stores'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get store details (admin only)
  static Future<Map<String, dynamic>> getAdminStoreDetails(String storeId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stores/$storeId'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'store': data['store'] ?? {}, 'performance': data['performance'] ?? {}};
      }
      return {'success': false, 'message': 'Failed to load store details'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get revenue analytics (admin only)
  static Future<Map<String, dynamic>> getAdminRevenue() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/revenue'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': 'Failed to load revenue'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get support tickets (admin only)
  static Future<Map<String, dynamic>> getSupportTickets({
    String? statusFilter,
    String? ticketType,
    String? search,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (statusFilter != null) queryParams['status_filter'] = statusFilter;
      if (ticketType != null) queryParams['ticket_type'] = ticketType;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/support/tickets')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'tickets': data['tickets'] ?? [], 'counts': data['counts'] ?? {}};
      }
      return {'success': false, 'message': 'Failed to load tickets'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get RFID requests (admin only)
  static Future<Map<String, dynamic>> getRfidRequests({
    String? statusFilter,
    String? search,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (statusFilter != null) queryParams['status_filter'] = statusFilter;
      if (search != null) queryParams['search'] = search;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/rfid/requests')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'requests': data['requests'] ?? [],
          'stats': data['stats'] ?? {},
        };
      }
      return {'success': false, 'message': 'Failed to load RFID requests'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Approve RFID request (admin only)
  static Future<Map<String, dynamic>> approveRfidRequest(String requestId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/rfid/requests/$requestId/approve'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Request approved'};
      }
      return {'success': false, 'message': 'Failed to approve request'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Reject RFID request (admin only)
  static Future<Map<String, dynamic>> rejectRfidRequest(String requestId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/rfid/requests/$requestId/reject'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Request rejected'};
      }
      return {'success': false, 'message': 'Failed to reject request'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Delete RFID request (admin only - rejected requests only)
  static Future<Map<String, dynamic>> deleteRfidRequest(String requestId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/rfid/requests/$requestId'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Request deleted'};
      }
      return {'success': false, 'message': 'Failed to delete request'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get admin profile (admin only)
  static Future<Map<String, dynamic>> getAdminProfile() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/profile'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'profile': data};
      }
      return {'success': false, 'message': 'Failed to load profile'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Update admin profile (admin only)
  static Future<Map<String, dynamic>> updateAdminProfile({
    String? fullName,
    String? phone,
    String? region,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final queryParams = <String, String>{};
      if (fullName != null) queryParams['full_name'] = fullName;
      if (phone != null) queryParams['phone'] = phone;
      if (region != null) queryParams['region'] = region;
      
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/profile')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      
      final response = await http.patch(uri, headers: headers);
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Profile updated'};
      }
      return {'success': false, 'message': 'Failed to update profile'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Toggle customer active status (blacklist/activate)
  static Future<Map<String, dynamic>> toggleCustomerStatus(String customerId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/customers/$customerId/toggle-status'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'customer': data['customer'], 'message': data['message']};
      }
      return {'success': false, 'message': 'Failed to update customer status'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Toggle store active status (blacklist/activate)
  static Future<Map<String, dynamic>> toggleStoreStatus(String storeId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/admin/stores/$storeId/toggle-status'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'store': data['store'], 'message': data['message']};
      }
      return {'success': false, 'message': 'Failed to update store status'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  // ============================================================
  // STORE RFID TAG MANAGEMENT
  // ============================================================

  /// Register a single RFID tag mapped to a product SKU
  static Future<Map<String, dynamic>> registerRfidTag(String uid, String sku) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeRfidRegister}'),
        headers: headers,
        body: jsonEncode({'uid': uid, 'sku': sku}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Bulk register multiple RFID tags
  static Future<Map<String, dynamic>> bulkRegisterRfidTags(List<Map<String, String>> tags) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeRfidBulkRegister}'),
        headers: headers,
        body: jsonEncode({'tags': tags}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Get all RFID tags for the store
  static Future<Map<String, dynamic>> getStoreRfidTags({String? status, String? sku}) async {
    try {
      final headers = await _getAuthHeaders();
      String url = '${ApiConfig.baseUrl}${ApiConfig.storeRfidTags}';
      final params = <String>[];
      if (status != null) params.add('status=$status');
      if (sku != null) params.add('sku=$sku');
      if (params.isNotEmpty) url += '?${params.join('&')}';

      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'tags': [], 'total': 0};
    } catch (e) {
      return {'tags': [], 'total': 0};
    }
  }

  /// Remap an RFID tag to a new SKU
  static Future<Map<String, dynamic>> remapRfidTag(String tagId, String newSku) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeRfidTags}/$tagId'),
        headers: headers,
        body: jsonEncode({'new_sku': newSku}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Delete an RFID tag mapping
  static Future<Map<String, dynamic>> deleteRfidTag(String tagId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeRfidTags}/$tagId'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // ============================================================
  // STORE ORDER MANAGEMENT
  // ============================================================

  /// Get all orders for the store
  static Future<Map<String, dynamic>> getStoreOrders({String? statusFilter}) async {
    try {
      final headers = await _getAuthHeaders();
      String url = '${ApiConfig.baseUrl}${ApiConfig.storeOrders}';
      if (statusFilter != null) url += '?status_filter=$statusFilter';

      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'orders': [], 'total': 0};
    } catch (e) {
      return {'orders': [], 'total': 0};
    }
  }

  /// Accept a pending order
  static Future<Map<String, dynamic>> acceptOrder(String orderId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeOrders}$orderId/accept'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Complete an accepted order
  static Future<Map<String, dynamic>> completeOrder(String orderId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeOrders}$orderId/complete'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Reject an order
  static Future<Map<String, dynamic>> rejectOrder(String orderId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.storeOrders}$orderId/reject'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // ============================================================
  // CUSTOMER RFID SCANNING
  // ============================================================

  /// Scan an RFID tag — looks up product and adds to cart
  static Future<Map<String, dynamic>> scanRfidTag(String uid) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.rfidScan}'),
        headers: headers,
        body: jsonEncode({'uid': uid}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}

