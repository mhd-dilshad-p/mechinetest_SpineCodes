import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/vegetable.dart';
import '../../domain/repositories/vegetable_repository.dart';
import '../../data/models/vegetable_model.dart';

class VegetableProvider with ChangeNotifier {
  final VegetableRepository repository;

  VegetableProvider({required this.repository}) {
    _loadFromLocal();
  }

  List<Vegetable> _vegetables = [];
  List<Vegetable> get vegetables => _vegetables;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localData = prefs.getString('local_vegetables');
      if (localData != null) {
        final List decoded = jsonDecode(localData);
        _vegetables = decoded.map((item) {
          final map = Map<String, dynamic>.from(item);
          // Map to base Vegetable to avoid type errors
          return VegetableModel.fromMap(map, map['id'] ?? '');
        }).cast<Vegetable>().toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading vegetables from local: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> vegetableMaps = _vegetables.map((v) {
        // Convert any Vegetable to a Map using the model's logic
        final map = VegetableModel(
          id: v.id,
          name: v.name,
          price: v.price,
          unit: v.unit,
          availableUnits: v.availableUnits,
          stockQuantity: v.stockQuantity,
          status: v.status,
          createdDate: v.createdDate,
          imageUrl: v.imageUrl,
          sortOrder: v.sortOrder,
        ).toMap();
        map['id'] = v.id;
        return map;
      }).toList();
      
      await prefs.setString('local_vegetables', jsonEncode(vegetableMaps));
    } catch (e) {
      debugPrint('Error saving vegetables to local: $e');
    }
  }

  void fetchVegetables() {
    _isLoading = true;
    notifyListeners();
    repository.getVegetables().listen((data) {
      _vegetables = data;
      _saveToLocal();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Firestore fetch error: $e');
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addVegetable(Vegetable vegetable) async {
    // Optimistic update
    _vegetables.add(vegetable);
    _saveToLocal();
    notifyListeners();
    
    try {
      await repository.addVegetable(vegetable);
    } catch (e) {
      debugPrint('Firestore add failed: $e');
      // Re-throw to allow UI to show error, even though it's saved locally
      throw Exception("Saved locally, but failed to sync with cloud: $e");
    }
  }

  Future<void> updateVegetable(Vegetable vegetable) async {
    final index = _vegetables.indexWhere((v) => v.id == vegetable.id);
    if (index != -1) {
      _vegetables[index] = vegetable;
      _saveToLocal();
      notifyListeners();
    }
    
    try {
      await repository.updateVegetable(vegetable);
    } catch (e) {
      debugPrint('Firestore update failed: $e');
      throw Exception("Updated locally, but failed to sync with cloud: $e");
    }
  }

  Future<void> deleteVegetable(String id) async {
    _vegetables.removeWhere((v) => v.id == id);
    _saveToLocal();
    notifyListeners();
    
    try {
      await repository.deleteVegetable(id);
    } catch (e) {
      debugPrint('Firestore delete failed: $e');
    }
  }
}
