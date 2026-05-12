import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:store_module/domain/entities/order.dart';
import 'package:store_module/presentation/screens/navigation_menu.dart';
import 'package:store_module/presentation/screens/profile_screen.dart';
import 'package:store_module/presentation/screens/order_details_screen.dart';
import '../providers/order_provider.dart';
import '../../core/enums.dart';
import 'package:intl/intl.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final orders = orderProvider.orders;

    final completedCount = orders.where((o) => o.status == OrderStatus.completed).length;
    final pendingCount = orders.where((o) => o.status == OrderStatus.pending).length;
    final totalCount = orders.length;

    final screenWidth = MediaQuery.of(context).size.width;
    final topPadding = MediaQuery.of(context).padding.top;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, topPadding + 20, 24, 40),
            decoration: const BoxDecoration(
              color: Color(0xFF2D2926),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Green Valley Grocery',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth < 360 ? 20 : 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Fresh Vegetables Store',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    _buildCircleIconButton(Icons.menu, () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const NavigationMenu()));
                    }),
                    const SizedBox(width: 12),
                    _buildCircleIconButton(Icons.person_outline, () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ProfileScreen()));
                    }),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Stats Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Scheduled',
                    value: pendingCount.toString(),
                    color: const Color(0xFFFF5C00),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Order',
                    value: totalCount.toString(),
                    color: const Color(0xFFFFB800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Completed',
                    value: completedCount.toString(),
                    color: const Color(0xFF00C853),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Orders Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Orders',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2926),
                  ),
                ),
                TextButton(
                  onPressed: () {}, // Parent handles View All
                  child: const Text(
                    'View All',
                    style: TextStyle(color: Color(0xFF4A80FF), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          // Scheduled Orders List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: orders.where((o) => o.status == OrderStatus.pending).length > 5 
                ? 5 
                : orders.where((o) => o.status == OrderStatus.pending).length,
            itemBuilder: (context, index) {
              final scheduledOrders = orders.where((o) => o.status == OrderStatus.pending).toList();
              final order = scheduledOrders[index];
              return _OrderCard(order: order);
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCircleIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmallScreen ? 12 : 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: isSmallScreen ? 4 : 8),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmallScreen ? 22 : 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => OrderDetailsScreen(order: order)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.shopName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2926),
              ),
            ),
            const SizedBox(height: 12),
            ...order.items.take(3).toList().asMap().entries.map<Widget>((entry) {
              final idx = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(
                      '$idx ${item.name}',
                      style: const TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                    const Spacer(),
                    Text(
                      '${item.quantity} ${item.unit.name}',
                      style: const TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ],
                ),
              );
            }).toList(),
            if (order.items.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+ ${order.items.length - 3} more items',
                  style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                DateFormat('dd/MM/yyyy, hh:mma').format(order.createdDate).toLowerCase(),                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
