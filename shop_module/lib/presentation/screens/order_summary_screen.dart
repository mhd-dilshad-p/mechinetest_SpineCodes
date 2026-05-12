import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/order.dart';
import '../../core/enums.dart';

class OrderSummaryScreen extends StatelessWidget {
  const OrderSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final authProvider = context.watch<AuthProvider>();

    final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    void confirmOrder() async {
      if (cartProvider.items.isEmpty) return;

      final userId = authProvider.repository.getUserId();
      if (userId == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final shopDoc = await FirebaseFirestore.instance.collection('shops').doc(userId).get();
        String shopName = 'Unknown Shop';
        
        if (shopDoc.exists) {
          final data = shopDoc.data();
          if (data != null && data['shopName'] != null) {
            shopName = data['shopName'];
          }
        }

        final order = OrderEntity(
          id: '',
          shopId: userId,
          shopName: shopName,
          items: cartProvider.items,
          totalAmount: cartProvider.totalAmount,
          status: OrderStatus.pending,
          createdDate: DateTime.now(),
        );

        final success = await orderProvider.placeOrder(order);
        
        if (context.mounted) {
          Navigator.pop(context); // Remove loading

          if (success) {
            cartProvider.clear();
            _showSuccessDialog(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(orderProvider.error ?? 'Failed to place order')),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Summary', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F7FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE3EFFF)),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow('Order ID', orderId, isBlue: true),
                        const SizedBox(height: 16),
                        _buildInfoRowWithIcon(Icons.storefront_outlined, 'Store', 'Green Valley Wholesale'),
                        const SizedBox(height: 12),
                        _buildInfoRowWithIcon(Icons.inventory_2_outlined, 'Items', '${cartProvider.items.length} Items'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Ordered items',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D2926)),
                  ),
                  const SizedBox(height: 20),
                  // Items List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cartProvider.items.length,
                    itemBuilder: (context, index) {
                      final item = cartProvider.items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Text('${index + 1} ', style: const TextStyle(fontSize: 15, color: Colors.black87)),
                            Text(item.name, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                            const Spacer(),
                            Text(
                              '${item.quantity} ${item.unit.toString().split('.').last[0].toUpperCase()}${item.unit.toString().split('.').last.substring(1)}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  // Total Items Row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Items',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2D2926)),
                        ),
                        Text(
                          cartProvider.totalItemCount.toString().padLeft(2, '0'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2D2926)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Confirm Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            child: ElevatedButton(
              onPressed: cartProvider.items.isEmpty ? null : confirmOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4C73FF),
                disabledBackgroundColor: const Color(0xFF4C73FF).withOpacity(0.5),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text(
                'Confirm Order',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Gradient Section with Icon
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFE8EEFF),
                        Colors.white,
                      ],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Large subtle checkmark background
                      Icon(
                        Icons.check,
                        color: const Color(0xFF4C73FF).withOpacity(0.05),
                        size: 150,
                      ),
                      // Small sharp checkmark
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3FF),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Color(0xFF4C73FF),
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
                  child: Column(
                    children: [
                      const Text(
                        'Order Placed Successfully!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4C73FF),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your order has been received and will be\nprocessed soon.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[600],
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 25),
                      // Optional: Keep the button but styled to fit the new look or remove if strictly following image 2
                      // The user said "change to this" showing image 2 which has no button, but for UX we need one.
                      // Let's make it a more subtle button or just allow tap-to-dismiss.
                      InkWell(
                        onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5D84FF),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4C73FF).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Great!',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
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
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBlue = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: isBlue ? const Color(0xFF4A80FF) : const Color(0xFF2D2926),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRowWithIcon(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(color: Color(0xFF2D2926), fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ],
    );
  }
}
