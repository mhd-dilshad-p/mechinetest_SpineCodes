import '../../core/enums.dart';

class Vegetable {
  final String id;
  final String name;
  final double price;
  final VegetableUnit unit;
  final int stockQuantity;
  final VegetableStatus status;
  final DateTime createdDate;
  final List<VegetableUnit> availableUnits;
  final int sortOrder;
  final String? imageUrl;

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

  Vegetable copyWith({
    String? id,
    String? name,
    double? price,
    VegetableUnit? unit,
    List<VegetableUnit>? availableUnits,
    int? stockQuantity,
    VegetableStatus? status,
    DateTime? createdDate,
    String? imageUrl,
    int? sortOrder,
  }) {
    return Vegetable(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      availableUnits: availableUnits ?? this.availableUnits,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      status: status ?? this.status,
      createdDate: createdDate ?? this.createdDate,
      imageUrl: imageUrl ?? this.imageUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
