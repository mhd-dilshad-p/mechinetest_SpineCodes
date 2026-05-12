import '../entities/order.dart';
import '../../core/enums.dart';

abstract class OrderRepository {
  Stream<List<OrderEntity>> getOrders({String? shopId});
  Future<void> placeOrder(OrderEntity order);
  Future<void> updateOrderStatus(String id, OrderStatus status);
}
