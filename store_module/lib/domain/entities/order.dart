import '../../core/enums.dart';
import 'order_item.dart';

class OrderEntity {
  final String id;
  final String shopId;
  final String shopName;
  final List<OrderItem> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdDate;

  OrderEntity({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdDate,
  });
}
