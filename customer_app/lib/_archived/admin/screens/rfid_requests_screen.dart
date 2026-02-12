// ============================================================
// rfid_requests_screen.dart - RFID Tag Requests with Auto-Refresh
// ============================================================
// Manage and approve RFID tag requests from stores.
// Features:
// - Real API data with auto-refresh on actions
// - Instant UI update after approve/reject
// - Debounced search
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';

class RfidRequestsScreen extends StatefulWidget {
  const RfidRequestsScreen({super.key});

  @override
  State<RfidRequestsScreen> createState() => _RfidRequestsScreenState();
}

class _RfidRequestsScreenState extends State<RfidRequestsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _requests = [];
  Map<String, dynamic> _stats = {};
  String _statusFilter = 'all';
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _loadRequests();
    });
  }

  Future<void> _loadRequests() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getRfidRequests(
        statusFilter: _statusFilter == 'all' ? null : _statusFilter,
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );
      
      if (result['success'] && mounted) {
        final list = result['requests'] as List? ?? [];
        setState(() {
          _requests = list.map((r) => r as Map<String, dynamic>).toList();
          _stats = result['stats'] ?? {};
        });
      }
    } catch (e) {
      debugPrint('Error loading RFID requests: $e');
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _approveRequest(Map<String, dynamic> request) async {
    try {
      final result = await ApiService.approveRfidRequest(request['id']);
      if (mounted && result['success'] == true) {
        // Instantly update local state
        setState(() {
          final index = _requests.indexWhere((r) => r['id'] == request['id']);
          if (index != -1) {
            _requests[index]['status'] = 'approved';
            _requests[index]['admin_notes'] = 'Approved by admin';
          }
          // Update stats
          final pending = (_stats['pending'] ?? 1) - 1;
          final approved = (_stats['approved'] ?? 0) + 1;
          _stats['pending'] = pending < 0 ? 0 : pending;
          _stats['approved'] = approved;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request approved successfully!'),
            backgroundColor: Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error approving request: $e');
    }
  }

  Future<void> _rejectRequest(Map<String, dynamic> request) async {
    try {
      final result = await ApiService.rejectRfidRequest(request['id']);
      if (mounted && result['success'] == true) {
        // Instantly update local state
        setState(() {
          final index = _requests.indexWhere((r) => r['id'] == request['id']);
          if (index != -1) {
            _requests[index]['status'] = 'rejected';
            _requests[index]['admin_notes'] = 'Rejected by admin';
          }
          // Update stats
          final pending = (_stats['pending'] ?? 1) - 1;
          _stats['pending'] = pending < 0 ? 0 : pending;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request rejected'),
            backgroundColor: Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error rejecting request: $e');
    }
  }

  Future<void> _deleteRequest(Map<String, dynamic> request) async {
    try {
      final result = await ApiService.deleteRfidRequest(request['id']);
      if (mounted && result['success'] == true) {
        // Remove from local state
        setState(() {
          _requests.removeWhere((r) => r['id'] == request['id']);
          // Update stats
          final total = (_stats['total_requests'] ?? 1) - 1;
          _stats['total_requests'] = total < 0 ? 0 : total;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request deleted'),
            backgroundColor: Color(0xFF6B7280),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error deleting request: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalRequests = _stats['total_requests'] ?? _requests.length;
    int pending = _stats['pending'] ?? 0;
    int approved = _stats['approved'] ?? 0;
    int totalTags = _stats['total_tags'] ?? 0;

    return Container(
      color: const Color(0xFF0F0F23),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.nfc_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RFID Requests', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('Manage and approve RFID tag requests', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  _statBadge('$pending Pending', const Color(0xFFF97316)),
                  const SizedBox(width: 10),
                  _statBadge('$approved Approved', const Color(0xFF22C55E)),
                  const SizedBox(width: 10),
                  _statBadge('$totalTags Total Tags', const Color(0xFF3B82F6)),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Search and Filter
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Search by store name or manager...',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon: Icon(Icons.search, color: Color(0xFF00D4AA), size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _statusFilter,
                    dropdownColor: const Color(0xFF252540),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                    icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF00D4AA), size: 20),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Status')),
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(value: 'approved', child: Text('Approved')),
                      DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                    ],
                    onChanged: (value) {
                      setState(() => _statusFilter = value ?? 'all');
                      _loadRequests();
                    },
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF252540),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                SizedBox(width: 50, child: Text('#', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                Expanded(flex: 2, child: Text('STORE / MANAGER', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                Expanded(child: Text('TAGS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                Expanded(flex: 2, child: Text('PURPOSE', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                SizedBox(width: 80, child: Text('PRIORITY', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                SizedBox(width: 90, child: Text('STATUS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12))),
                SizedBox(width: 180, child: Text('ACTIONS', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.center)),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Requests List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF00D4AA), strokeWidth: 2))
                : _requests.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: _requests.length,
                        itemBuilder: (context, index) => _buildRequestRow(index, _requests[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _statBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.nfc, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 20),
          const Text('No RFID Requests', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('No pending RFID tag requests at the moment.', style: TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildRequestRow(int index, Map<String, dynamic> request) {
    final status = request['status'] ?? 'pending';
    final statusColor = status == 'approved' ? const Color(0xFF22C55E)
                      : status == 'rejected' ? const Color(0xFFEF4444)
                      : const Color(0xFFF97316);
    final priorityColor = (request['priority'] ?? '').toString().toLowerCase() == 'high' 
                        ? const Color(0xFFEF4444) 
                        : const Color(0xFFF97316);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          // Index
          SizedBox(width: 50, child: Text('${index + 1}', style: const TextStyle(color: Colors.white38, fontSize: 13))),
          
          // Store & Manager
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.nfc, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request['store_name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13), overflow: TextOverflow.ellipsis),
                      Text(request['manager_name'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Tags
          Expanded(child: Text('${request['tag_count'] ?? 0} tags', style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w600, fontSize: 13))),
          
          // Purpose
          Expanded(flex: 2, child: Text(request['purpose'] ?? '-', style: const TextStyle(color: Colors.white60, fontSize: 13), overflow: TextOverflow.ellipsis)),
          
          // Priority
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: priorityColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(request['priority'] ?? 'Medium', style: TextStyle(color: priorityColor, fontSize: 11, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            ),
          ),
          
          // Status
          SizedBox(
            width: 90,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            ),
          ),
          
          // Actions
          SizedBox(
            width: 180,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // View Details
                Tooltip(
                  message: 'View Details',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showRequestDetails(request),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.visibility_outlined, color: Color(0xFF3B82F6), size: 16),
                      ),
                    ),
                  ),
                ),
                if (status == 'pending') ...[
                  const SizedBox(width: 6),
                  // Approve
                  Tooltip(
                    message: 'Approve',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _approveRequest(request),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.check, color: Color(0xFF22C55E), size: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Reject
                  Tooltip(
                    message: 'Reject',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _rejectRequest(request),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.close, color: Color(0xFFEF4444), size: 16),
                        ),
                      ),
                    ),
                  ),
                ],
                if (status == 'rejected') ...[
                  const SizedBox(width: 6),
                  // Delete
                  Tooltip(
                    message: 'Delete Request',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _deleteRequest(request),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B7280).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.delete_outline, color: Color(0xFF6B7280), size: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRequestDetails(Map<String, dynamic> request) {
    final status = request['status'] ?? 'pending';
    final statusColor = status == 'approved' ? const Color(0xFF22C55E)
                      : status == 'rejected' ? const Color(0xFFEF4444)
                      : const Color(0xFFF97316);
    
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 450,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.nfc_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(request['store_name'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(dialogContext), icon: const Icon(Icons.close, color: Colors.white54, size: 20)),
                ],
              ),
              const SizedBox(height: 24),
              // Details
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF252540),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _detailRow('Manager', request['manager_name'], Icons.person_outline),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Tag Count', '${request['tag_count']} tags', Icons.nfc_rounded),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Purpose', request['purpose'], Icons.description_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Priority', request['priority'], Icons.priority_high),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Request Date', request['request_date'], Icons.calendar_today_outlined),
                    const Divider(color: Colors.white10, height: 20),
                    _detailRow('Expected Delivery', request['expected_delivery'], Icons.local_shipping_outlined),
                    if (request['admin_notes']?.isNotEmpty == true) ...[
                      const Divider(color: Colors.white10, height: 20),
                      _detailRow('Notes', request['admin_notes'], Icons.note_outlined),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Actions
              Row(
                children: [
                  if (status == 'pending') ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _rejectRequest(request);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFEF4444),
                          side: const BorderSide(color: Color(0xFFEF4444)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _approveRequest(request);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Approve', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ] else
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Close', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String? value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00D4AA), size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13))),
        Text(value?.isNotEmpty == true ? value! : 'N/A', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
