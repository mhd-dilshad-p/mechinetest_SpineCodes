import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/enums.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_item.dart';

class OrderModel extends OrderEntity {
  OrderModel({
    required super.id,
    required super.shopId,
    required super.shopName,
    required super.items,
    required super.totalAmount,
    required super.status,
    required super.createdDate,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      shopId: map['shopId'] ?? '',
      shopName: map['shopName'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => OrderItemModel.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: double.tryParse(map['totalAmount']?.toString() ?? '0') ?? 0.0,
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last.toLowerCase() == map['status']?.toString().toLowerCase(),
        orElse: () => OrderStatus.pending,
      ),
      createdDate: _parseDate(map),
    );
  }

  static DateTime _parseDate(Map<String, dynamic> map) {
    try {
      if (map['createdDate'] is Timestamp) {
        return (map['createdDate'] as Timestamp).toDate();
      }
      if (map['createdAt'] is Timestamp) {
        return (map['createdAt'] as Timestamp).toDate();
      }
      final dateStr = map['createdDate']?.toString() ?? map['createdAt']?.toString();
      if (dateStr != null) {
        return DateTime.tryParse(dateStr) ?? DateTime.now();
      }
    } catch (e) {
      debugPrint("Error parsing date in OrderModel: $e");
    }
    return DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'shopName': shopName,
      'items': items.map((item) => OrderItemModel.fromEntity(item).toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status.toString().split('.').last,
      'createdDate': Timestamp.fromDate(createdDate),
    };
  }
}

class OrderItemModel extends OrderItem {
  OrderItemModel({
    required super.vegetableId,
    required super.name,
    required super.price,
    required super.quantity,
    required super.unit,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      vegetableId: map['vegetableId'] ?? '',
      name: map['name'] ?? '',
      price: double.tryParse(map['price']?.toString() ?? '0') ?? 0.0,
      quantity: int.tryParse(map['quantity']?.toString() ?? '0') ?? 0,
      unit: VegetableUnit.values.firstWhere(
        (e) => e.toString().split('.').last == map['unit'],
        orElse: () => VegetableUnit.kg,
      ),
    );
  }

  factory OrderItemModel.fromEntity(OrderItem entity) {
    return OrderItemModel(
      vegetableId: entity.vegetableId,
      name: entity.name,
      price: entity.price,
      quantity: entity.quantity,
      unit: entity.unit,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vegetableId': vegetableId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'unit': unit.toString().split('.').last,
    };
  }
}
