import 'package:flutter/material.dart';
import 'package:shop_module/core/enums.dart';
import '../../domain/entities/vegetable.dart';
import '../../domain/repositories/vegetable_repository.dart';

class VegetableProvider with ChangeNotifier {
  final VegetableRepository repository;

  VegetableProvider({required this.repository});

  List<Vegetable> _vegetables = [];
  List<Vegetable> get vegetables => _vegetables;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isDemoMode = false;
  bool get isDemoMode => _isDemoMode;

  void fetchVegetables() {
    _isLoading = true;
    debugPrint('[VegetableProvider] Fetching vegetables...');
    repository.getVegetables().listen((data) {
      debugPrint('[VegetableProvider] Received ${data.length} vegetables from Firestore.');
      if (data.isEmpty) {
        debugPrint('[VegetableProvider] No data in Firestore. Loading backup demo data.');
        _vegetables = _getBackupData();
        _isDemoMode = true;
      } else {
        _vegetables = data;
        _isDemoMode = false;
      }
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      debugPrint('[VegetableProvider] Error fetching vegetables: $error. Loading backup demo data.');
      _vegetables = _getBackupData();
      _isDemoMode = true;
      _isLoading = false;
      notifyListeners();
    });
  }

  List<Vegetable> _getBackupData() {
    return [
      Vegetable(
        id: 'backup_onion',
        name: 'Onion',
        price: 23,
        unit: VegetableUnit.kg,
        availableUnits: [VegetableUnit.kg],
        stockQuantity: 12,
        status: VegetableStatus.available,
        createdDate: DateTime.now(),
      ),
      Vegetable(
        id: 'backup_tomato',
        name: 'Tomato',
        price: 59,
        unit: VegetableUnit.piece,
        availableUnits: [VegetableUnit.piece],
        stockQuantity: 25,
        status: VegetableStatus.available,
        createdDate: DateTime.now(),
      ),
    ];
  }

  // Admin methods (used in Store App)
  Future<void> addVegetable(Vegetable vegetable) async {
    await repository.addVegetable(vegetable);
  }

  Future<void> updateVegetable(Vegetable vegetable) async {
    await repository.updateVegetable(vegetable);
  }

  Future<void> deleteVegetable(String id) async {
    await repository.deleteVegetable(id);
  }
}
