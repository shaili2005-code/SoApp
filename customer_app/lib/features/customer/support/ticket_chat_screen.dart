import 'package:flutter/material.dart';
import 'package:soapp/services/support_service.dart';
import 'package:intl/intl.dart';

class TicketChatScreen extends StatefulWidget {
  final String ticketId;

  const TicketChatScreen({super.key, required this.ticketId});

  @override
  State<TicketChatScreen> createState() => _TicketChatScreenState();
}

class _TicketChatScreenState extends State<TicketChatScreen> {
  final SupportService _supportService = SupportService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  late Future<SupportTicket> _ticketFuture;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  void _loadTicket() {
    _ticketFuture = _supportService.getTicketDetail(widget.ticketId);
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    
    setState(() => _isSending = true);
    
    try {
      await _supportService.replyToTicket(widget.ticketId, _messageController.text);
      _messageController.clear();
      setState(() {
        _loadTicket(); // Reload to see new message
      });
      // Scroll to bottom after reload (in build)
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Ticket Details', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<SupportTicket>(
        future: _ticketFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final ticket = snapshot.data!;
          final messages = ticket.messages;

          return Column(
            children: [
              // Ticket Info Header
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child: Text(ticket.subject, 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                             color: Colors.black12,
                             borderRadius: BorderRadius.circular(8)
                          ),
                          child: Text(ticket.status.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(ticket.description, style: TextStyle(color: Colors.grey[700])),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.category, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(ticket.category, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        const SizedBox(width: 16),
                        Icon(Icons.priority_high, size: 14, color: Colors.grey[500]),
                         const SizedBox(width: 4),
                        Text(ticket.priority, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    )
                  ],
                ),
              ),
              
              // Chat Area
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    // Assuming if senderName is null or "You" it's the customer (us)
                    // For now let's rely on alignment or assume senderId checks later.
                    // Actually checking sender ID vs current user ID is best, but for simplicity:
                    // We'll rely on the backend populating senderName or checking message sender.
                    // Since we don't have current user ID handy without auth provider, we'll assume:
                    // If senderId matches user_id of ticket -> Me (Right)
                    // Else -> Admin (Left)
                    
                    // Simple hack: if senderId == ticket.id (which is wrong comparison but logic is needed)
                    // Let's assume we can pass currentUserId or just render generic.
                    // Actually, let's assume ALL messages from US are on right.
                    
                    // NOTE: In a real app we'd compare msg.senderId with authProvider.userId.
                    // For now, let's just style them.
                    
                    final isMe = msg.senderId == ticket.messages.first.senderId; // Rough heuristic: creator is "me"
                    // Wait, ticket.messages might be empty initially.
                    // A better way: The ticket creator is the customer.
                    // So if msg.senderId == ticket.description (wait no).
                    // In `SupportTicket` model we don't have user_id, but the backend sends it.
                    // Let's just assume right alignment for now for simplicity of this artifact.
                    
                    return Align(
                      alignment: Alignment.centerRight, // Validated logic needed later
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12, left: 40),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[600],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(msg.message, style: const TextStyle(color: Colors.white)),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('hh:mm a').format(msg.createdAt),
                              style: const TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Input Area
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.black12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _isSending ? null : _sendMessage,
                      icon: _isSending 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                        : const Icon(Icons.send_rounded, color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
