// ============================================================
// store_profile_screen.dart - Store Profile Settings (Live API)
// ============================================================
// Fetches the real store record for the logged-in owner.
// Features:
// - View and edit store information (name, phone, address, etc.)
// - Live stats (products, orders, RFID tags)
// - Operating hours & store status toggle
// ============================================================

import 'package:flutter/material.dart';
import '../../../services/api_service.dart';

class StoreProfileScreen extends StatefulWidget {
  const StoreProfileScreen({super.key});

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen> {
  static const Color primaryColor = Color(0xFFF59E0B);
  static const Color primaryLight = Color(0xFFFBBF24);

  bool _isEditing = false;
  bool _isLoading = true;

  // Store data from API
  Map<String, dynamic> _storeData = {};

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _zipController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _zipController = TextEditingController();
    _descriptionController = TextEditingController();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final result = await ApiService.getStoreProfile();
      if (result['success'] == true && mounted) {
        final data = result['data'] as Map<String, dynamic>;
        setState(() {
          _storeData = data;
          _nameController.text = data['name'] ?? '';
          _phoneController.text = data['phone'] ?? '';
          _addressController.text = data['address'] ?? '';
          _cityController.text = data['city'] ?? '';
          _zipController.text = data['zip_code'] ?? '';
          _descriptionController.text = data['description'] ?? '';
        });
      }
    } catch (e) {
      debugPrint('Error loading store profile: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: primaryColor));
    }

    if (_storeData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store, color: Colors.white.withOpacity(0.3), size: 64),
            const SizedBox(height: 16),
            Text('No store found for this account',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadProfile, child: const Text('Retry')),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column - Store Info
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildStoreCard(),
                    const SizedBox(height: 24),
                    _buildContactInfo(),
                    const SizedBox(height: 24),
                    _buildAddressInfo(),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Right column - Stats & Hours
              Expanded(
                child: Column(
                  children: [
                    _buildStatsCard(),
                    const SizedBox(height: 24),
                    _buildOperatingHours(),
                    const SizedBox(height: 24),
                    _buildStoreStatus(),
                  ],
                ),
              ),
            ],
          ),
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
            const Text('Store Profile',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Manage your store information and settings',
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
          ],
        ),
        Row(
          children: [
            if (_isEditing) ...[
              OutlinedButton(
                onPressed: () {
                  // Reset controllers to original data
                  _nameController.text = _storeData['name'] ?? '';
                  _phoneController.text = _storeData['phone'] ?? '';
                  _addressController.text = _storeData['address'] ?? '';
                  _cityController.text = _storeData['city'] ?? '';
                  _zipController.text = _storeData['zip_code'] ?? '';
                  _descriptionController.text = _storeData['description'] ?? '';
                  setState(() => _isEditing = false);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF252540)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _saveChanges,
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Save Changes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ] else
              ElevatedButton.icon(
                onPressed: () => setState(() => _isEditing = true),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('Edit Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStoreCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [primaryColor, primaryLight]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(Icons.storefront_rounded, color: Colors.white, size: 40),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isEditing)
                      _buildEditField(_nameController, 'Store Name')
                    else
                      Text(_storeData['name'] ?? 'Unnamed Store',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _storeData['status']?.toString().toUpperCase() ?? 'PENDING',
                        style: const TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_storeData['code'] != null)
                      Text('Code: ${_storeData['code']}',
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('About', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (_isEditing)
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true, fillColor: const Color(0xFF252540),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            )
          else
            Text(_storeData['description'] ?? 'No description',
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return _buildSection(
      title: 'Contact Information',
      icon: Icons.contact_phone_outlined,
      children: [
        _buildInfoRow('Email', _storeData['email'] ?? 'N/A', Icons.email_outlined, editable: false),
        const SizedBox(height: 16),
        _buildInfoRow('Phone', _storeData['phone'] ?? 'N/A', Icons.phone_outlined,
            editable: true, controller: _phoneController),
      ],
    );
  }

  Widget _buildAddressInfo() {
    return _buildSection(
      title: 'Store Address',
      icon: Icons.location_on_outlined,
      children: [
        _buildInfoRow('Street Address', _storeData['address'] ?? 'N/A', Icons.home_outlined,
            editable: true, controller: _addressController),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildInfoRow('City', _storeData['city'] ?? 'N/A', Icons.location_city_outlined,
                  editable: true, controller: _cityController),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildInfoRow('ZIP Code', _storeData['zip_code'] ?? 'N/A', Icons.pin_drop_outlined,
                  editable: true, controller: _zipController),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoRow('State', _storeData['state'] ?? 'N/A', Icons.map_outlined, editable: false),
      ],
    );
  }

  Widget _buildSection({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: primaryColor, size: 20),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon,
      {bool editable = false, TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        const SizedBox(height: 6),
        if (_isEditing && editable && controller != null)
          TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: primaryColor, size: 18),
              filled: true, fillColor: const Color(0xFF252540),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          )
        else
          Row(children: [
            Icon(icon, color: Colors.white.withOpacity(0.4), size: 18),
            const SizedBox(width: 10),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ]),
      ],
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.analytics_outlined, color: primaryColor, size: 20),
            const SizedBox(width: 10),
            const Text('Store Stats', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 20),
          _buildStatItem('Total Products', '${_storeData['total_products'] ?? 0}', Icons.inventory_2_outlined),
          const SizedBox(height: 14),
          _buildStatItem('Total Orders', '${_storeData['total_orders'] ?? 0}', Icons.shopping_bag_outlined),
          const SizedBox(height: 14),
          _buildStatItem('Active RFID Tags', '${_storeData['active_rfid_tags'] ?? 0}', Icons.nfc),
          const SizedBox(height: 14),
          _buildStatItem(
              'Member Since',
              _storeData['created_at'] != null
                  ? _storeData['created_at'].toString().split(' ').first
                  : 'N/A',
              Icons.calendar_today_outlined),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: const Color(0xFF252540), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: primaryColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
        ),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildOperatingHours() {
    final hours = _storeData['hours'] as Map<String, dynamic>? ?? {};
    final openTime = hours['open'] ?? 'N/A';
    final closeTime = hours['close'] ?? 'N/A';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252540)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.schedule_outlined, color: primaryColor, size: 20),
            const SizedBox(width: 10),
            const Text('Operating Hours',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _buildTimeBox('Opens', openTime, Icons.wb_sunny_outlined, const Color(0xFF22C55E))),
            const SizedBox(width: 12),
            Expanded(child: _buildTimeBox('Closes', closeTime, Icons.nightlight_outlined, const Color(0xFF6366F1))),
          ]),
        ],
      ),
    );
  }

  Widget _buildTimeBox(String label, String time, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: const Color(0xFF252540), borderRadius: BorderRadius.circular(8)),
          child: Row(children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(time, style: const TextStyle(color: Colors.white)),
          ]),
        ),
      ],
    );
  }

  Widget _buildStoreStatus() {
    final isActive = _storeData['is_active'] == true;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? const Color(0xFF22C55E).withOpacity(0.3)
              : const Color(0xFFEF4444).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text('Store Status', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
              ]),
              Switch(
                value: isActive,
                onChanged: (value) async {
                  final result = await ApiService.updateStoreProfile({'is_active': value});
                  if (result['success'] == true) {
                    setState(() => _storeData['is_active'] = value);
                  }
                },
                activeColor: const Color(0xFF22C55E),
                inactiveThumbColor: const Color(0xFFEF4444),
                inactiveTrackColor: const Color(0xFFEF4444).withOpacity(0.3),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(isActive ? 'Store is Open' : 'Store is Closed',
              style: TextStyle(
                  color: isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                  fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            isActive ? 'Customers can see and order from your store' : 'Your store is hidden from customers',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        filled: true, fillColor: const Color(0xFF252540),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }

  Future<void> _saveChanges() async {
    final updates = <String, dynamic>{};

    if (_nameController.text != (_storeData['name'] ?? '')) {
      updates['name'] = _nameController.text;
    }
    if (_phoneController.text != (_storeData['phone'] ?? '')) {
      updates['phone'] = _phoneController.text;
    }
    if (_addressController.text != (_storeData['address'] ?? '')) {
      updates['address'] = _addressController.text;
    }
    if (_cityController.text != (_storeData['city'] ?? '')) {
      updates['city'] = _cityController.text;
    }
    if (_zipController.text != (_storeData['zip_code'] ?? '')) {
      updates['zip_code'] = _zipController.text;
    }
    if (_descriptionController.text != (_storeData['description'] ?? '')) {
      updates['description'] = _descriptionController.text;
    }

    if (updates.isEmpty) {
      setState(() => _isEditing = false);
      return;
    }

    final result = await ApiService.updateStoreProfile(updates);
    if (mounted) {
      if (result['success'] == true) {
        // Reload profile to get fresh data
        await _loadProfile();
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text('Profile updated successfully!'),
            ]),
            backgroundColor: const Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Update failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
