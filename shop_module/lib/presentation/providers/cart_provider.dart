import 'package:flutter/material.dart';
import '../../domain/entities/order_item.dart';
import '../../domain/entities/vegetable.dart';
import '../../core/enums.dart';

class CartProvider with ChangeNotifier {
  final Map<String, OrderItem> _items = {};

  List<OrderItem> get items => _items.values.toList();

  int get totalItemCount {
    int count = 0;
    _items.forEach((_, item) => count += item.quantity);
    return count;
  }

  double get totalAmount {
    double total = 0;
    _items.forEach((key, item) {
      total += item.subtotal;
    });
    return total;
  }

  bool addItem(Vegetable vegetable, String unit) {
    final key = '${vegetable.id}_$unit';
    final currentQty = _items[key]?.quantity ?? 0;
    
    if (currentQty >= vegetable.stockQuantity) {
      // Cannot add more than stock
      return false;
    }

    if (_items.containsKey(key)) {
      _items.update(
        key,
        (existingItem) => OrderItem(
          vegetableId: existingItem.vegetableId,
          name: existingItem.name,
          price: existingItem.price,
          quantity: existingItem.quantity + 1,
          unit: existingItem.unit,
        ),
      );
    } else {
      _items.putIfAbsent(
        key,
        () => OrderItem(
          vegetableId: vegetable.id,
          name: vegetable.name,
          price: vegetable.price,
          quantity: 1,
          unit: _stringToUnit(unit),
        ),
      );
    }
    notifyListeners();
    return true;
  }

  void updateQuantity(Vegetable vegetable, String unit, int quantity) {
    final key = '${vegetable.id}_$unit';
    
    // Validate stock
    final effectiveQty = quantity > vegetable.stockQuantity ? vegetable.stockQuantity : quantity;

    if (effectiveQty <= 0) {
      _items.remove(key);
    } else {
      if (_items.containsKey(key)) {
        _items.update(
          key,
          (existingItem) => OrderItem(
            vegetableId: existingItem.vegetableId,
            name: existingItem.name,
            price: existingItem.price,
            quantity: effectiveQty,
            unit: existingItem.unit,
          ),
        );
      } else {
        _items.putIfAbsent(
          key,
          () => OrderItem(
            vegetableId: vegetable.id,
            name: vegetable.name,
            price: vegetable.price,
            quantity: effectiveQty,
            unit: _stringToUnit(unit),
          ),
        );
      }
    }
    notifyListeners();
  }

  void removeOneItem(String vegetableId, String unit) {
    final key = '${vegetableId}_$unit';
    if (!_items.containsKey(key)) return;
    if (_items[key]!.quantity > 1) {
      _items.update(
        key,
        (existingItem) => OrderItem(
          vegetableId: existingItem.vegetableId,
          name: existingItem.name,
          price: existingItem.price,
          quantity: existingItem.quantity - 1,
          unit: existingItem.unit,
        ),
      );
    } else {
      _items.remove(key);
    }
    notifyListeners();
  }

  void removeVegetable(String vegetableId) {
    _items.removeWhere((key, item) => item.vegetableId == vegetableId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  int getQuantity(String vegetableId, String unit) {
    final key = '${vegetableId}_$unit';
    return _items[key]?.quantity ?? 0;
  }

  String getSummary(String vegetableId) {
    final vegItems = _items.values.where((item) => item.vegetableId == vegetableId).toList();
    if (vegItems.isEmpty) return '';
    return vegItems.map((item) {
      final unitName = item.unit.toString().split('.').last;
      return '${unitName[0].toUpperCase()}${unitName.substring(1)} ${item.quantity}';
    }).join(', ');
  }

  VegetableUnit _stringToUnit(String unitStr) {
    return VegetableUnit.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == unitStr.toLowerCase(),
      orElse: () => VegetableUnit.kg,
    );
  }
}
