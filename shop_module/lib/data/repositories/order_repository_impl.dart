import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/enums.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/firebase_remote_data_source.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  OrderRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<OrderEntity>> getOrders({String? shopId}) {
    Query query = remoteDataSource.orders;
    if (shopId != null) {
      query = query.where('shopId', isEqualTo: shopId);
    }

    return query.snapshots().map((snapshot) {
      // Diagnostic logging
      print("Order fetch (Shop): ${snapshot.docs.length} documents found");

      final orders = snapshot.docs.map((doc) {
        try {
          return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        } catch (e) {
          print("Error parsing order ${doc.id}: $e");
          rethrow;
        }
      }).toList();

      // Sort in memory
      orders.sort((a, b) => b.createdDate.compareTo(a.createdDate));
      return orders;
    });
  }

  @override
  Future<void> placeOrder(OrderEntity order) async {
    final model = OrderModel(
      id: order.id,
      shopId: order.shopId,
      shopName: order.shopName,
      items: order.items,
      totalAmount: order.totalAmount,
      status: order.status,
      createdDate: order.createdDate,
    );

    // Using transaction to ensure stock validation and deduction
    await remoteDataSource.firestore.runTransaction((transaction) async {
      final vegDocs = <DocumentReference, DocumentSnapshot>{};
      
      // 1. All Reads first
      for (var item in order.items) {
        final vegRef = remoteDataSource.vegetables.doc(item.vegetableId);
        if (!vegDocs.containsKey(vegRef)) {
          vegDocs[vegRef] = await transaction.get(vegRef);
        }
      }

      // 2. All Writes second
      for (var item in order.items) {
        final vegRef = remoteDataSource.vegetables.doc(item.vegetableId);
        final vegDoc = vegDocs[vegRef]!;
        
        if (!vegDoc.exists) {
          throw Exception("Vegetable ${item.name} not found");
        }
        
        final vegData = vegDoc.data() as Map<String, dynamic>?;
        final currentStock = vegData?['stockQuantity'] ?? 0;
        if (currentStock < item.quantity) {
          throw Exception("Insufficient stock for ${item.name}");
        }
        
        transaction.update(vegRef, {
          'stockQuantity': currentStock - item.quantity,
          if (currentStock - item.quantity == 0) 'status': VegetableStatus.outOfStock.toString().split('.').last,
        });
      }
      
      transaction.set(remoteDataSource.orders.doc(), model.toMap());
    });
  }

  @override
  Future<void> updateOrderStatus(String id, OrderStatus status) async {
    await remoteDataSource.orders.doc(id).update({
      'status': status.toString().split('.').last,
    });
  }
}
