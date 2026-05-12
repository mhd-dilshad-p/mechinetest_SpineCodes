import 'package:flutter/material.dart';
import 'dart:async';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../../core/enums.dart';

class OrderProvider with ChangeNotifier {
  final OrderRepository repository;
  StreamSubscription? _subscription;

  OrderProvider({required this.repository});

  List<OrderEntity> _orders = [];
  List<OrderEntity> get orders => _orders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> fetchOrders({String? shopId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await _subscription?.cancel();
    
    final completer = Completer<void>();
    bool firstLoad = true;

    _subscription = repository.getOrders(shopId: shopId).listen(
      (data) {
        print("OrderProvider (Shop) received ${data.length} orders");
        _orders = data;
        _isLoading = false;
        notifyListeners();
        if (firstLoad) {
          firstLoad = false;
          if (!completer.isCompleted) completer.complete();
        }
      },
      onError: (e) {
        print("OrderProvider (Shop) error: $e");
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
        if (firstLoad) {
          firstLoad = false;
          if (!completer.isCompleted) completer.complete();
        }
      },
    );

    return completer.future;
  }

  Future<bool> placeOrder(OrderEntity order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await repository.placeOrder(order);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateStatus(String id, OrderStatus status) async {
    await repository.updateOrderStatus(id, status);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
