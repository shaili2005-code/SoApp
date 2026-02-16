import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:soapp/services/api_service.dart';
import 'package:soapp/core/constants/api_constants.dart';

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
  final ApiService _apiService = ApiService();

  Future<List<SupportTicket>> getMyTickets() async {
    final response = await _apiService.get('/customer/support/');
    
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => SupportTicket.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tickets');
    }
  }

  Future<SupportTicket> createTicket(String subject, String description, String category, String priority) async {
    final response = await _apiService.post('/customer/support/', body: {
      'subject': subject,
      'description': description,
      'category': category,
      'priority': priority,
    });

    if (response.statusCode == 201) {
      return SupportTicket.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create ticket');
    }
  }

  Future<SupportTicket> getTicketDetail(String ticketId) async {
    final response = await _apiService.get('/customer/support/$ticketId');

    if (response.statusCode == 200) {
      return SupportTicket.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load ticket details');
    }
  }

  Future<TicketMessage> replyToTicket(String ticketId, String message) async {
    final response = await _apiService.post('/customer/support/$ticketId/reply', body: {
      'message': message,
    });

    if (response.statusCode == 200) {
      return TicketMessage.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to send reply');
    }
  }
}
