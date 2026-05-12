import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/vegetable_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../../core/enums.dart';
import '../widgets/vegetable_card.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
import 'previous_order_details_screen.dart';
import 'schedule_order_screen.dart';
import '../providers/order_provider.dart';
import '../../data/models/vegetable_model.dart';

class ShopHomeScreen extends StatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final vegProvider = context.watch<VegetableProvider>();
    final cartProvider = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final authProvider = context.watch<AuthProvider>();
    final size = MediaQuery.of(context).size;

    // Initial fetch if not already done
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (orderProvider.orders.isEmpty && !orderProvider.isLoading) {
        final userId = authProvider.repository.getUserId();
        orderProvider.fetchOrders(shopId: userId);
      }
    });

    final allVegetables = vegProvider.vegetables;
    final vegetables = allVegetables.where((v) => 
      v.name.toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Custom Header
          Container(
            padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF4C73FF),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Green Valley Grocery',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Fresh Vegetables Store',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                          ),
                        ),
                        if (cartProvider.totalItemCount > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                '${cartProvider.totalItemCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.person_outline, color: Colors.white, size: 28),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location and Change Store
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Veg Graam, 12, Vegetable Market...',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF4C73FF).withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Change store',
                          style: TextStyle(color: Color(0xFF4C73FF), fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Banners
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScheduleOrderScreen()),
                  ),
                  child: _buildBanner(
                    icon: Icons.access_time,
                    text: 'Order in advance.',
                    color: const Color(0xFFFFF8E1),
                    textColor: const Color(0xFF8D6E12),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    final orderProvider = context.read<OrderProvider>();
                    
                    if (orderProvider.orders.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No previous orders found.')),
                      );
                      return;
                    }

                    final lastOrder = orderProvider.orders.first;
                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PreviousOrderDetailsScreen(order: lastOrder),
                      ),
                    );
                  },
                  child: _buildBanner(
                    icon: Icons.refresh,
                    text: 'Repeat the last order.',
                    color: const Color(0xFFE8F5E9),
                    textColor: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 20),

                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => searchQuery = val),
                    decoration: const InputDecoration(
                      hintText: 'Search vegetables...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: Color(0xFF4C73FF)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Vegetable List Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'All Vegetables',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    if (vegetables.isNotEmpty)
                      Text(
                        'Total: ${vegetables.length}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Sync Warning
                if (vegProvider.isDemoMode)
                  Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.sync_problem, color: Colors.orange, size: 20),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Showing demo items. Sync with store failed.',
                            style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton(
                          onPressed: () => vegProvider.fetchVegetables(),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                          child: const Text('Retry', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 7),

                // Vegetable List
                vegProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: List.generate(vegetables.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: index == vegetables.length - 1 ? 0 : 15),
                            child: VegetableCard(vegetable: vegetables[index]),
                          );
                        }),
                      ),
                const SizedBox(height: 120), // Extra space for bottom button
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text(
              'ഓർഡർ ചെയ്യുക',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4C73FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBanner({required IconData icon, required String text, required Color color, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
