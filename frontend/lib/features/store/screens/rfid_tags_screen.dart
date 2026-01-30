// ============================================================
// rfid_tags_screen.dart - RFID Tag Management
// ============================================================
// Features:
// - View existing RFID tag requests
// - Request new NFC tags
// - Track request status
// ============================================================

import 'package:flutter/material.dart';

class RfidTagsScreen extends StatefulWidget {
  const RfidTagsScreen({super.key});

  @override
  State<RfidTagsScreen> createState() => _RfidTagsScreenState();
}

class _RfidTagsScreenState extends State<RfidTagsScreen> {
  static const Color primaryColor = Color(0xFFF59E0B);
  static const Color primaryLight = Color(0xFFFBBF24);
  
  // Mock RFID requests
  final List<Map<String, dynamic>> _rfidRequests = [
    {
      'id': 'RFID-001',
      'quantity': 50,
      'purpose': 'New product inventory',
      'status': 'Approved',
      'date': '28 Jan 2026',
      'approvedDate': '29 Jan 2026',
    },
    {
      'id': 'RFID-002',
      'quantity': 100,
      'purpose': 'Store expansion - new shelves',
      'status': 'Pending',
      'date': '30 Jan 2026',
      'approvedDate': null,
    },
    {
      'id': 'RFID-003',
      'quantity': 25,
      'purpose': 'Replace damaged tags',
      'status': 'Pending',
      'date': '30 Jan 2026',
      'approvedDate': null,
    },
    {
      'id': 'RFID-004',
      'quantity': 200,
      'purpose': 'Bulk inventory restock',
      'status': 'Rejected',
      'date': '25 Jan 2026',
      'approvedDate': null,
      'rejectionReason': 'Maximum limit exceeded. Please request in smaller batches.',
    },
  ];

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return const Color(0xFF22C55E);
      case 'Pending':
        return const Color(0xFFF59E0B);
      case 'Rejected':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_circle_rounded;
      case 'Pending':
        return Icons.hourglass_top_rounded;
      case 'Rejected':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildStatsCards(),
          const SizedBox(height: 32),
          _buildRequestsList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RFID Tags',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Request and manage NFC tags for your products',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: _showRequestDialog,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('Request Tags'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    final approved = _rfidRequests.where((r) => r['status'] == 'Approved').length;
    final pending = _rfidRequests.where((r) => r['status'] == 'Pending').length;
    final totalTags = _rfidRequests
        .where((r) => r['status'] == 'Approved')
        .fold<int>(0, (sum, r) => sum + (r['quantity'] as int));

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Approved',
            '$approved',
            'Requests approved',
            Icons.check_circle_rounded,
            const Color(0xFF22C55E),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Pending Requests',
            '$pending',
            'Awaiting approval',
            Icons.hourglass_top_rounded,
            primaryColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Tags Received',
            '$totalTags',
            'Total tags allocated',
            Icons.nfc_rounded,
            const Color(0xFF6366F1),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Request History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF252540)),
          ),
          child: Column(
            children: _rfidRequests.asMap().entries.map((entry) {
              final index = entry.key;
              final request = entry.value;
              return Column(
                children: [
                  _buildRequestItem(request),
                  if (index < _rfidRequests.length - 1)
                    const Divider(color: Color(0xFF252540), height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRequestItem(Map<String, dynamic> request) {
    final statusColor = _getStatusColor(request['status']);
    final statusIcon = _getStatusIcon(request['status']);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(statusIcon, color: statusColor, size: 22),
          ),
          const SizedBox(width: 16),
          // Request details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      request['id'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        request['status'],
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  request['purpose'],
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                if (request['rejectionReason'] != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Color(0xFFEF4444), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            request['rejectionReason'],
                            style: const TextStyle(
                              color: Color(0xFFEF4444),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, 
                         color: Colors.white.withValues(alpha: 0.4), size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'Requested: ${request['date']}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 11,
                      ),
                    ),
                    if (request['approvedDate'] != null) ...[
                      const SizedBox(width: 16),
                      Icon(Icons.check, color: Colors.white.withValues(alpha: 0.4), size: 12),
                      const SizedBox(width: 4),
                      Text(
                        'Approved: ${request['approvedDate']}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Quantity badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF252540),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  '${request['quantity']}',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'tags',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRequestDialog() {
    final quantityController = TextEditingController();
    final purposeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.nfc_rounded, color: primaryColor),
            const SizedBox(width: 10),
            const Text('Request RFID Tags', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fill in the details to request NFC tags for your products.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  hintText: 'e.g., 50',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                  prefixIcon: Icon(Icons.numbers, color: primaryColor, size: 20),
                  filled: true,
                  fillColor: const Color(0xFF252540),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: purposeController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Purpose',
                  labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  hintText: 'e.g., New product inventory',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Icon(Icons.description_outlined, color: primaryColor, size: 20),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF252540),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _rfidRequests.insert(0, {
                  'id': 'RFID-00${_rfidRequests.length + 1}',
                  'quantity': int.tryParse(quantityController.text) ?? 10,
                  'purpose': purposeController.text.isNotEmpty 
                      ? purposeController.text 
                      : 'General inventory',
                  'status': 'Pending',
                  'date': '30 Jan 2026',
                  'approvedDate': null,
                });
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('RFID tag request submitted!'),
                  backgroundColor: primaryColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }
}
