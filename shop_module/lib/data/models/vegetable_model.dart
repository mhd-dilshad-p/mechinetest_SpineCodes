import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/enums.dart';
import '../../domain/entities/vegetable.dart';

class VegetableModel extends Vegetable {
  VegetableModel({
    required super.id,
    required super.name,
    required super.price,
    required super.unit,
    required super.availableUnits,
    required super.stockQuantity,
    required super.status,
    required super.createdDate,
    super.imageUrl,
    super.sortOrder = 0,
  });

  factory VegetableModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return VegetableModel(
      id: id,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      unit: VegetableUnit.values.firstWhere(
        (e) => e.toString().split('.').last == map['unit'],
        orElse: () => VegetableUnit.kg,
      ),
      availableUnits: (map['availableUnits'] as List<dynamic>?)
              ?.map((e) => VegetableUnit.values.firstWhere(
                    (v) => v.toString().split('.').last == e,
                    orElse: () => VegetableUnit.kg,
                  ))
              .toList() ??
          [VegetableUnit.kg],
      stockQuantity: (map['stockQuantity'] ?? 0).toInt(),
      status: VegetableStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => VegetableStatus.outOfStock,
      ),
      createdDate: parseDate(map['createdDate']),
      imageUrl: map['imageUrl'],
      sortOrder: (map['sortOrder'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'unit': unit.toString().split('.').last,
      'availableUnits': availableUnits.map((e) => e.toString().split('.').last).toList(),
      'stockQuantity': stockQuantity,
      'status': status.toString().split('.').last,
      'createdDate': createdDate.toIso8601String(),
      'imageUrl': imageUrl,
      'sortOrder': sortOrder,
    };
  }
}
