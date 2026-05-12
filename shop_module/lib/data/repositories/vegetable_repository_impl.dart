import 'package:flutter/rendering.dart';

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
      debugPrint('[VegetableRepository] Snapshot received with ${snapshot.docs.length} docs.');
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        debugPrint('[VegetableRepository] Processing doc: ${doc.id}, name: ${data['name']}');
        return VegetableModel.fromMap(data, doc.id);
      }).toList();
    });
  }

  @override
  Future<void> addVegetable(Vegetable vegetable) async {
    final model = VegetableModel(
      id: vegetable.id,
      name: vegetable.name,
      price: vegetable.price,
      unit: vegetable.unit,
      stockQuantity: vegetable.stockQuantity,
      status: vegetable.status,
      createdDate: vegetable.createdDate,
      availableUnits: vegetable.availableUnits,
    );
    await remoteDataSource.vegetables.add(model.toMap());
  }

  @override
  Future<void> updateVegetable(Vegetable vegetable) async {
    final model = VegetableModel(
      id: vegetable.id,
      name: vegetable.name,
      price: vegetable.price,
      unit: vegetable.unit,
      stockQuantity: vegetable.stockQuantity,
      status: vegetable.status,
      createdDate: vegetable.createdDate,
      availableUnits: vegetable.availableUnits,
    );
    await remoteDataSource.vegetables.doc(vegetable.id).update(model.toMap());
  }

  @override
  Future<void> deleteVegetable(String id) async {
    await remoteDataSource.vegetables.doc(id).delete();
  }
}
