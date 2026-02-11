// ============================================================
// rfid_tags_screen.dart - RFID Tag Management (Live API)
// ============================================================
// Store owner can:
// - View all registered RFID tags
// - Register new tags (UID → SKU mapping)
// - Filter by status (active/sold/damaged)
// - Delete tag mappings
// ============================================================

import 'package:flutter/material.dart';
import '../../../services/api_service.dart';

class RfidTagsScreen extends StatefulWidget {
  const RfidTagsScreen({super.key});
  @override
  State<RfidTagsScreen> createState() => _RfidTagsScreenState();
}

class _RfidTagsScreenState extends State<RfidTagsScreen> {
  List<Map<String, dynamic>> _tags = [];
  int _total = 0;
  bool _loading = true;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    setState(() => _loading = true);
    final status = _filterStatus == 'all' ? null : _filterStatus;
    final result = await ApiService.getStoreRfidTags(status: status);
    setState(() {
      _tags = List<Map<String, dynamic>>.from(result['tags'] ?? []);
      _total = result['total'] ?? 0;
      _loading = false;
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active': return const Color(0xFF4CAF50);
      case 'sold': return const Color(0xFFFF9800);
      case 'damaged': return const Color(0xFFF44336);
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active': return Icons.check_circle;
      case 'sold': return Icons.shopping_bag;
      case 'damaged': return Icons.warning;
      default: return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTags,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildStatsRow(),
              const SizedBox(height: 20),
              _buildFilters(),
              const SizedBox(height: 16),
              _buildTagsList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showRegisterDialog,
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add),
        label: const Text('Register Tag'),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.nfc, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('RFID Tags', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              Text('$_total tags registered', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    final active = _tags.where((t) => t['status'] == 'active').length;
    final sold = _tags.where((t) => t['status'] == 'sold').length;
    final damaged = _tags.where((t) => t['status'] == 'damaged').length;

    return Row(
      children: [
        _buildStatCard('Active', '$active', const Color(0xFF4CAF50), Icons.check_circle),
        const SizedBox(width: 12),
        _buildStatCard('Sold', '$sold', const Color(0xFFFF9800), Icons.shopping_bag),
        const SizedBox(width: 12),
        _buildStatCard('Damaged', '$damaged', const Color(0xFFF44336), Icons.warning),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['all', 'active', 'sold', 'damaged'];
    return Row(
      children: filters.map((f) {
        final selected = _filterStatus == f;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(f[0].toUpperCase() + f.substring(1)),
            selected: selected,
            selectedColor: const Color(0xFF6C63FF),
            backgroundColor: const Color(0xFF1A1F36),
            labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70, fontSize: 13),
            onSelected: (_) {
              setState(() => _filterStatus = f);
              _loadTags();
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTagsList() {
    if (_loading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }
    if (_tags.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F36),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(Icons.nfc, color: Colors.white.withOpacity(0.3), size: 48),
            const SizedBox(height: 12),
            Text('No RFID tags found', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16)),
            const SizedBox(height: 8),
            Text('Tap + to register a tag', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14)),
          ],
        ),
      );
    }

    return Column(
      children: _tags.map((tag) => _buildTagItem(tag)).toList(),
    );
  }

  Widget _buildTagItem(Map<String, dynamic> tag) {
    final status = tag['status'] ?? 'unknown';
    final color = _getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F36),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_getStatusIcon(status), color: color, size: 24),
        ),
        title: Text(
          tag['product_name'] ?? 'Unknown Product',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('UID: ${tag['uid']}', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
            Text('SKU: ${tag['sku']}', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            if (status == 'active') ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _deleteTag(tag),
                child: Icon(Icons.delete_outline, color: Colors.red.withOpacity(0.6), size: 20),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRegisterDialog() {
    final uidController = TextEditingController();
    final skuController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text('Register RFID Tag', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: uidController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'RFID Tag UID',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                prefixIcon: const Icon(Icons.nfc, color: Color(0xFF6C63FF)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: skuController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Product SKU',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                prefixIcon: const Icon(Icons.qr_code, color: Color(0xFF4ECDC4)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4ECDC4)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () async {
              final uid = uidController.text.trim();
              final sku = skuController.text.trim();
              if (uid.isEmpty || sku.isEmpty) return;

              Navigator.pop(ctx);
              final result = await ApiService.registerRfidTag(uid, sku);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Done'),
                    backgroundColor: (result['success'] == true) ? Colors.green : Colors.red,
                  ),
                );
                _loadTags();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTag(Map<String, dynamic> tag) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text('Delete Tag?', style: TextStyle(color: Colors.white)),
        content: Text('Remove tag ${tag['uid']}?', style: TextStyle(color: Colors.white.withOpacity(0.7))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await ApiService.deleteRfidTag(tag['id']);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Done'), backgroundColor: Colors.green),
        );
        _loadTags();
      }
    }
  }
}
