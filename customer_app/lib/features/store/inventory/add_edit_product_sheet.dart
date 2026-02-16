import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/widgets/custom_textfield.dart';
import 'package:soapp/features/store/inventory/store_scan_screen.dart';

class AddEditProductSheet extends StatefulWidget {
  final Map<String, dynamic>? product;
  final VoidCallback onSave;

  const AddEditProductSheet({super.key, this.product, required this.onSave});

  @override
  State<AddEditProductSheet> createState() => _AddEditProductSheetState();
}

class _AddEditProductSheetState extends State<AddEditProductSheet> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _descController;
  late TextEditingController _categoryController;
  
  String? _barcode;
  String? _nfcTagId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?['name'] ?? '');
    _skuController = TextEditingController(text: p?['sku'] ?? '');
    _priceController = TextEditingController(text: p?['price']?.toString() ?? '');
    _stockController = TextEditingController(text: p?['stock_quantity']?.toString() ?? '0');
    _descController = TextEditingController(text: p?['description'] ?? '');
    _categoryController = TextEditingController(text: p?['category'] ?? 'General');
    
    _barcode = p?['barcode'];
    _nfcTagId = p?['nfc_tag_id'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> result;
      if (widget.product == null) {
        // Create
        result = await ApiService.createProduct(
          name: _nameController.text,
          price: double.parse(_priceController.text),
          stockQuantity: int.parse(_stockController.text),
          sku: _skuController.text,
          category: _categoryController.text,
          description: _descController.text,
          barcode: _barcode,
          nfcTagId: _nfcTagId,
        );
      } else {
        // Update
        result = await ApiService.updateProduct(
          productId: widget.product!['id'],
          name: _nameController.text,
          price: double.parse(_priceController.text),
          stockQuantity: int.parse(_stockController.text),
          sku: _skuController.text,
          category: _categoryController.text,
          description: _descController.text,
        );
      }

      if (mounted) {
        setState(() => _isLoading = false);
        if (result['success']) {
          Navigator.pop(context);
          widget.onSave();
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text(widget.product == null ? 'Product Added' : 'Product Updated')),
          );
        } else {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text(result['message'] ?? 'Operation failed')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error saving product')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Full screen height modal
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(
                 widget.product == null ? 'Add Product' : 'Edit Product', 
                 style: AppTextStyles.heading
               ),
               IconButton(
                 icon: const Icon(Icons.close),
                 onPressed: () => Navigator.pop(context),
               )
            ],
          ),
          const SizedBox(height: 24),
          
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Product Name',
                      controller: _nameController,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Price',
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Stock',
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'SKU',
                      controller: _skuController,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Category',
                      controller: _categoryController,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Description',
                      controller: _descController,
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Scan Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _buildIdRow('Barcode', _barcode),
                          const Divider(),
                          _buildIdRow('NFC Tag ID', _nfcTagId),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context, 
                                  MaterialPageRoute(builder: (_) => const StoreScanScreen())
                                );
                                
                                if (result != null && result is Map<String, dynamic>) {
                                  setState(() {
                                    if (result['nfc_tag_id'] != null) {
                                      _nfcTagId = result['nfc_tag_id'];
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('NFC Tag Linked!', style: TextStyle(color: Colors.white)), backgroundColor: AppColors.success)
                                      );
                                    }
                                    if (result['barcode'] != null) {
                                      _barcode = result['barcode'];
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Barcode Linked!', style: TextStyle(color: Colors.white)), backgroundColor: AppColors.success)
                                      );
                                    }
                                  });
                                }
                              },
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Scan to Link'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white) 
                : const Text('Save Product', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildIdRow(String label, String? value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.body),
        Text(
          value ?? 'Not linked', 
          style: AppTextStyles.caption.copyWith(
            color: value != null ? AppColors.success : AppColors.textMuted
          )
        ),
      ],
    );
  }
}
