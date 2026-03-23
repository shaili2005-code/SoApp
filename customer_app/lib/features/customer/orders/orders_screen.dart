import 'package:flutter/material.dart';
import 'package:soapp/services/api_service.dart';
import 'package:soapp/utils/theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _isLoading = true;
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final result = await ApiService.getOrders();
      if (mounted) {
        setState(() {
          if (result['success']) {
            _orders = result['orders'];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('My Orders', style: AppTextStyles.heading),
        centerTitle: false,
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _orders.isEmpty 
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceAlt,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 20),
                  Text('No orders yet', style: AppTextStyles.heading),
                  const SizedBox(height: 8),
                  Text('Your purchases will appear here', style: AppTextStyles.body),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final order = _orders[index];
                final isProcessing = order['status'] == 'pending' || order['status'] == 'processing';
                final isCompleted = order['status'] == 'completed' || order['status'] == 'delivered';
                
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppColors.cardShadow,
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order['order_number'] ?? 'Order #${order['id'].toString().substring(0, 8)}', style: AppTextStyles.subheading),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isProcessing ? AppColors.primary.withOpacity(0.1) : (isCompleted ? AppColors.success.withOpacity(0.1) : Colors.grey[100]),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              (order['status'] as String).toUpperCase(),
                              style: AppTextStyles.caption.copyWith(
                                color: isProcessing ? AppColors.primary : (isCompleted ? AppColors.success : Colors.grey),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Info Row
                      Row(
                        children: [
                          Icon(Icons.store, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(order['store_name'] ?? 'Unknown Store', style: AppTextStyles.body),
                          const Spacer(),
                          Text(
                            '${order['item_count'] ?? 0} items',
                            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      
                      // Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total Amount', style: AppTextStyles.caption),
                              Text('₹${order['total_amount']}', style: AppTextStyles.subheading),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () => _showOrderDetails(order),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            ),
                            child: const Text('View Details'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final items = order['items'] as List<dynamic>? ?? [];
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          maxChildSize: 0.85,
          builder: (_, scrollController) => Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              controller: scrollController,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Order Details', style: AppTextStyles.heading),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  order['order_number'] ?? 'Order #${order['id'].toString().substring(0, 8)}',
                  style: AppTextStyles.subheading.copyWith(color: AppColors.textSecondary),
                ),
                if (order['created_at'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Placed: ${order['created_at'].toString().substring(0, 10)}',
                    style: AppTextStyles.caption,
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),

                // Items
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text('No item details available', style: AppTextStyles.body),
                  )
                else
                  ...items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item['product_name'] ?? item['name'] ?? 'Product', style: AppTextStyles.subheading),
                                Text('Qty: ${item['quantity'] ?? 1}', style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                          Text(
                            '₹${(item['price'] ?? item['unit_price'] ?? 0).toStringAsFixed(2)}',
                            style: AppTextStyles.subheading,
                          ),
                        ],
                      ),
                    );
                  }),

                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),

                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppTextStyles.heading),
                    Text('₹${order['total_amount'] ?? '0.00'}', style: AppTextStyles.heading),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
