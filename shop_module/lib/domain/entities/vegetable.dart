import '../../core/enums.dart';

class Vegetable {
  final String id;
  final String name;
  final double price;
  final VegetableUnit unit;
  final List<VegetableUnit> availableUnits;
  final int stockQuantity;
  final VegetableStatus status;
  final DateTime createdDate;
  final String? imageUrl;
  final int sortOrder;

  Vegetable({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.availableUnits,
    required this.stockQuantity,
    required this.status,
    required this.createdDate,
    this.imageUrl,
    this.sortOrder = 0,
  });

  bool get isAvailable => status == VegetableStatus.available;
}
