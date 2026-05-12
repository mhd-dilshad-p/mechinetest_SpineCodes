import '../../core/enums.dart';

class OrderItem {
  final String vegetableId;
  final String name;
  final double price;
  final int quantity;
  final VegetableUnit unit;

  OrderItem({
    required this.vegetableId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.unit,
  });

  double get subtotal => price * quantity;
}
