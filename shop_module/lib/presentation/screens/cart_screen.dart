import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/vegetable_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/vegetable_card.dart';
import '../../data/models/vegetable_model.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_item.dart';
import '../../domain/entities/vegetable.dart';
import '../../core/enums.dart';
import 'order_summary_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vegProvider = context.watch<VegetableProvider>();
    final cartProvider = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final authProvider = context.watch<AuthProvider>();

    void placeOrder() async {
      if (cartProvider.items.isEmpty) return;

      final userId = authProvider.repository.getUserId();
      if (userId == null) return;

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final shopDoc = await FirebaseFirestore.instance.collection('shops').doc(userId).get();
        String shopName = 'Unknown Shop';
        
        if (shopDoc.exists == true) {
          final data = shopDoc.data();
          if (data != null && data['shopName'] != null) {
            shopName = data['shopName'];
          }
        }

        final order = OrderEntity(
          id: '', // Will be set by Firestore
          shopId: userId,
          shopName: shopName,
          items: cartProvider.items,
          totalAmount: cartProvider.totalAmount,
          status: OrderStatus.pending,
          createdDate: DateTime.now(),
        );

        final success = await orderProvider.placeOrder(order);
        
        if (context.mounted) {
          Navigator.pop(context); // Remove loading dialog

          if (success) {
            cartProvider.clear();
            Navigator.pop(context); // Go back to home
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order placed successfully!')),
            );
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
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text('Schedule Order', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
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
          // Date Picker & Search
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: Colors.white,
            child: Column(
              children: [
                // Date Field
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('12-02-2026', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
                      Icon(Icons.calendar_today_outlined, size: 20, color: Colors.black54),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Search Field
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: Colors.grey, size: 22),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: cartProvider.items.isEmpty
                ? const Center(child: Text('No items in order'))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: cartProvider.items.length,
                    itemBuilder: (context, index) {
                      final item = cartProvider.items[index];
                      // Find original vegetable to get available units
                      final vegetable = vegProvider.vegetables.firstWhere(
                        (v) => v.id == item.vegetableId,
                        orElse: () => VegetableModel(
                          id: item.vegetableId,
                          name: item.name,
                          price: item.price,
                          unit: item.unit,
                          availableUnits: [item.unit],
                          stockQuantity: 100,
                          status: VegetableStatus.available,
                          createdDate: DateTime.now(),
                        ),
                      );
                      
                      return _CartProductCard(
                        vegetable: vegetable,
                        item: item,
                        cartProvider: cartProvider,
                      );
                    },
                  ),
          ),
          
          // Bottom Buttons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      side: const BorderSide(color: Color(0xFFEEEEEE)),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrderSummaryScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4C73FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    child: const Text('Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartProductCard extends StatelessWidget {
  final Vegetable vegetable;
  final OrderItem item;
  final CartProvider cartProvider;

  const _CartProductCard({
    required this.vegetable,
    required this.item,
    required this.cartProvider,
  });

  @override
  Widget build(BuildContext context) {
    final units = vegetable.availableUnits.map((u) => u.toString().split('.').last).toList();
    final selectedUnit = item.unit.toString().split('.').last;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildVegetableImage(vegetable),
                ),
              ),
              const SizedBox(width: 12),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          vegetable.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D2926),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.close, color: Colors.red, size: 20),
                          onPressed: () => cartProvider.removeVegetable(vegetable.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Unit Chips & Qty selector Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Units
                        Wrap(
                          spacing: 8,
                          children: units.map((unit) {
                            final isSelected = selectedUnit == unit;
                            return InkWell(
                              onTap: () {
                                // For simplicity, if they tap another unit, we just change it in the cart
                                // (Implementation depends on cart provider logic)
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : const Color(0xFFF5F6F9),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF4C73FF) : Colors.transparent,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  unit,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? const Color(0xFF4C73FF) : Colors.grey[600],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        // Qty selector
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F6F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildQtyBtn(Icons.remove, () => cartProvider.removeOneItem(vegetable.id, selectedUnit)),
                              Container(
                                width: 35,
                                height: 35,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.symmetric(vertical: BorderSide(color: Colors.grey[300]!)),
                                ),
                                child: Text(
                                  item.quantity.toString().padLeft(2, '0'),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              _buildQtyBtn(Icons.add, () => cartProvider.addItem(vegetable, selectedUnit)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Icon(icon, size: 16, color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildVegetableImage(Vegetable vegetable) {
    if (vegetable.imageUrl != null && vegetable.imageUrl!.startsWith('base64:')) {
      try {
        final base64String = vegetable.imageUrl!.replaceFirst('base64:', '');
        return Image.memory(
          base64Decode(base64String),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    }
    return Image.asset(
      'assets/images/${vegetable.name.toLowerCase()}.png',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return const Icon(Icons.eco, color: Colors.green, size: 30);
  }
}
