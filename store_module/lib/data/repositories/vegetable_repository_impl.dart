import '../../domain/entities/vegetable.dart';
import '../../domain/repositories/vegetable_repository.dart';
import '../datasources/firebase_remote_data_source.dart';
import '../models/vegetable_model.dart';

class VegetableRepositoryImpl implements VegetableRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  VegetableRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<Vegetable>> getVegetables() {
    return remoteDataSource.vegetables
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return VegetableModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).cast<Vegetable>().toList();
    });
  }

  @override
  Future<void> addVegetable(Vegetable vegetable) async {
    final model = VegetableModel(
      id: vegetable.id,
      name: vegetable.name,
      price: vegetable.price,
      unit: vegetable.unit,
      availableUnits: vegetable.availableUnits,
      stockQuantity: vegetable.stockQuantity,
      status: vegetable.status,
      createdDate: vegetable.createdDate,
      imageUrl: vegetable.imageUrl,
      sortOrder: vegetable.sortOrder,
    );
    await remoteDataSource.vegetables.doc(vegetable.id).set(model.toMap());
  }

  @override
  Future<void> updateVegetable(Vegetable vegetable) async {
    final model = VegetableModel(
      id: vegetable.id,
      name: vegetable.name,
      price: vegetable.price,
      unit: vegetable.unit,
      availableUnits: vegetable.availableUnits,
      stockQuantity: vegetable.stockQuantity,
      status: vegetable.status,
      createdDate: vegetable.createdDate,
      imageUrl: vegetable.imageUrl,
      sortOrder: vegetable.sortOrder,
    );
    await remoteDataSource.vegetables.doc(vegetable.id).update(model.toMap());
  }

  @override
  Future<void> deleteVegetable(String id) async {
    await remoteDataSource.vegetables.doc(id).delete();
  }
}
