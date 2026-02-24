import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:soapp/services/api_service.dart';
import 'package:soapp/services/api_config.dart';
import 'package:soapp/services/auth_storage.dart';

class SupportTicket {
  final String id;
  final String userId;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final String status;
  final DateTime createdAt;
  final List<TicketMessage> messages;

  SupportTicket({
    required this.id,
    required this.userId,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.messages = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'],
      userId: json['user_id'],
      subject: json['subject'],
      description: json['description'],
      category: json['category'],
      priority: json['priority'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      messages: (json['messages'] as List<dynamic>?)
              ?.map((m) => TicketMessage.fromJson(m))
              .toList() ??
          [],
    );
  }
}

class TicketMessage {
  final String id;
  final String message;
  final String senderId;
  final DateTime createdAt;
  final String? senderName;

  TicketMessage({
    required this.id,
    required this.message,
    required this.senderId,
    required this.createdAt,
    this.senderName,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> json) {
    return TicketMessage(
      id: json['id'],
      message: json['message'],
      senderId: json['sender_id'],
      createdAt: DateTime.parse(json['created_at']),
      senderName: json['sender_name'],
    );
  }
}

class SupportService {
  static Future<Map<String, String>> _getAuthHeaders() async {
    final token = await AuthStorage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<SupportTicket>> getMyTickets() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/support/'),
        headers: await _getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> tickets = data is List ? data : (data['tickets'] ?? []);
        return tickets.map((json) => SupportTicket.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load tickets');
      }
    } catch (e) {
      throw Exception('Failed to load tickets: $e');
    }
  }

  static Future<SupportTicket> createTicket(
    String subject,
    String description,
    String category,
    String priority,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/support/'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({
          'subject': subject,
          'description': description,
          'category': category,
          'priority': priority,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return SupportTicket.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create ticket');
      }
    } catch (e) {
      throw Exception('Failed to create ticket: $e');
    }
  }

  static Future<SupportTicket> getTicketDetail(String ticketId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/support/$ticketId'),
        headers: await _getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        return SupportTicket.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load ticket details');
      }
    } catch (e) {
      throw Exception('Failed to load ticket details: $e');
    }
  }

  static Future<TicketMessage> replyToTicket(String ticketId, String message) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/v1/customer/support/$ticketId/reply'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        return TicketMessage.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to send reply');
      }
    } catch (e) {
      throw Exception('Failed to send reply: $e');
    }
  }
}
