import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../../core/enums.dart';
import '../../domain/entities/order.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderEntity order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Order Details',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderInfoCard(),
                  const SizedBox(height: 32),
                  const Text(
                    'Ordered items',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D2926)),
                  ),
                  const SizedBox(height: 20),
                  _buildOrderedItemsList(),
                  const SizedBox(height: 8),
                  _buildTotalItemsRow(),
                  const SizedBox(height: 24),
                  _buildEditButton(),
                ],
              ),
            ),
          ),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildOrderInfoCard() {
    final orderIdDisplay = order.id.length > 8 ? order.id.substring(0, 8).toUpperCase() : order.id.toUpperCase();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3EFFF), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Order ID', style: TextStyle(color: Colors.grey, fontSize: 14)),
              Text(
                'ORD$orderIdDisplay',
                style: const TextStyle(color: Color(0xFF4A80FF), fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.storefront_outlined, 'Shop', order.shopName),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            'Order Date',
            DateFormat('dd/MM/yyyy, hh:mma').format(order.createdDate).toLowerCase(),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.inventory_2_outlined, 'Items', '${order.items.length} Items'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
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

  Widget _buildOrderedItemsList() {
    return Column(
      children: order.items.asMap().entries.map<Widget>((entry) {
        final idx = entry.key + 1;
        final item = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Text('$idx ', style: const TextStyle(fontSize: 15, color: Colors.black87)),
              Text(item.name, style: const TextStyle(fontSize: 15, color: Colors.black87)),
              const Spacer(),
              Text(
                '${item.quantity} ${_capitalize(item.unit.name)}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Widget _buildTotalItemsRow() {
    return Container(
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
            order.items.length.toString().padLeft(2, '0'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2D2926)),
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {}, 
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text(
          'Edit Order',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  label: 'Reject Order',
                  isOutlined: true,
                  color: Colors.red,
                  onPressed: () => _updateStatus(context, OrderStatus.rejected),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  context,
                  label: 'Approve',
                  isOutlined: true,
                  color: Colors.grey.shade400,
                  textColor: Colors.black87,
                  onPressed: () => _updateStatus(context, OrderStatus.approved),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            label: 'Completed',
            isOutlined: false,
            color: Colors.white,
            bgColor: const Color(0xFF2D2926),
            onPressed: () => _updateStatus(context, OrderStatus.completed),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, {
    required String label,
    required bool isOutlined,
    required Color color,
    Color? bgColor,
    Color? textColor,
    required VoidCallback onPressed,
  }) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          label,
          style: TextStyle(color: textColor ?? color, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      );
    } else {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor ?? color,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Text(
          label,
          style: TextStyle(color: textColor ?? Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      );
    }
  }

  void _updateStatus(BuildContext context, OrderStatus status) {
    context.read<OrderProvider>().updateOrderStatus(order.id, status).then((_) {
      Navigator.pop(context);
    });
  }
}
