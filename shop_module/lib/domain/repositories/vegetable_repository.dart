import '../entities/vegetable.dart';

abstract class VegetableRepository {
  Stream<List<Vegetable>> getVegetables();
  Future<void> addVegetable(Vegetable vegetable);
  Future<void> updateVegetable(Vegetable vegetable);
  Future<void> deleteVegetable(String id);
}
