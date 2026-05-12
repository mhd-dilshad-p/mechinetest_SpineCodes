import 'package:uuid/uuid.dart';
import '../domain/entities/vegetable.dart';
import 'enums.dart';

class SeedData {
  static List<Vegetable> initialVegetables = [
    Vegetable(
      id: const Uuid().v4(),
      name: 'Tomato',
      price: 40.0,
      unit: VegetableUnit.kg,
      stockQuantity: 100,
      status: VegetableStatus.available,
      availableUnits: [VegetableUnit.kg],
      createdDate: DateTime.now(),
    ),
    Vegetable(
      id: const Uuid().v4(),
      name: 'Carrot',
      price: 60.0,
      unit: VegetableUnit.kg,
      stockQuantity: 50,
      status: VegetableStatus.available,
      availableUnits: [VegetableUnit.kg],
      createdDate: DateTime.now(),
    ),
    Vegetable(
      id: const Uuid().v4(),
      name: 'Onion',
      price: 30.0,
      unit: VegetableUnit.kg,
      stockQuantity: 200,
      status: VegetableStatus.available,
      availableUnits: [VegetableUnit.kg],
      createdDate: DateTime.now(),
    ),
  ];
}
