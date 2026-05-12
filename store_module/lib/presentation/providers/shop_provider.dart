import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';
import '../../data/models/shop_model.dart';
import '../../core/enums.dart';

class ShopProvider with ChangeNotifier {
  final ShopRepository repository;

  ShopProvider({required this.repository}) {
    _loadFromLocal();
  }

  List<Shop> _shops = [];
  List<Shop> get shops => _shops;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localData = prefs.getString('local_shops');
      if (localData != null) {
        final List decoded = jsonDecode(localData);
        _shops = decoded.map((item) {
          final map = Map<String, dynamic>.from(item);
          return ShopModel.fromMap(map, map['id'] ?? '');
        }).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading shops from local: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> shopMaps = _shops.map((s) {
        final model = ShopModel(
          id: s.id,
          shopName: s.shopName,
          ownerName: s.ownerName,
          email: s.email,
          phoneNumber: s.phoneNumber,
          address: s.address,
          status: s.status,
          createdDate: s.createdDate,
        );
        final map = model.toMap();
        map['id'] = s.id; // Ensure ID is included for loading back
        return map;
      }).toList();
      
      await prefs.setString('local_shops', jsonEncode(shopMaps));
    } catch (e) {
      debugPrint('Error saving shops to local: $e');
    }
  }

  void fetchShops() {
    _isLoading = true;
    notifyListeners();
    repository.getShops().listen((data) {
      if (data.isNotEmpty) {
        _shops = data;
        _saveToLocal();
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> addShop(Shop shop) async {
    _shops.add(shop);
    _saveToLocal();
    notifyListeners();
    try {
      await repository.addShop(shop);
    } catch (e) {
      debugPrint('Firestore add shop failed: $e');
    }
  }

  Future<void> updateShop(Shop shop) async {
    final index = _shops.indexWhere((s) => s.id == shop.id);
    if (index != -1) {
      _shops[index] = shop;
      _saveToLocal();
      notifyListeners();
    }
    try {
      await repository.updateShop(shop);
    } catch (e) {
      debugPrint('Firestore update shop failed: $e');
    }
  }

  Future<void> deleteShop(String id) async {
    _shops.removeWhere((s) => s.id == id);
    _saveToLocal();
    notifyListeners();
    try {
      await repository.deleteShop(id);
    } catch (e) {
      debugPrint('Firestore delete shop failed: $e');
    }
  }

  Future<void> toggleShopStatus(String id, bool currentIsBlocked) async {
    final index = _shops.indexWhere((s) => s.id == id);
    if (index != -1) {
      final updated = ShopModel(
        id: _shops[index].id,
        shopName: _shops[index].shopName,
        ownerName: _shops[index].ownerName,
        email: _shops[index].email,
        phoneNumber: _shops[index].phoneNumber,
        address: _shops[index].address,
        status: currentIsBlocked ? ShopStatus.active : ShopStatus.blocked,
        createdDate: _shops[index].createdDate,
      );
      _shops[index] = updated;
      _saveToLocal();
      notifyListeners();
    }
    try {
      await repository.updateShopStatus(id, !currentIsBlocked);
    } catch (e) {
      debugPrint('Firestore status toggle failed: $e');
    }
  }
}
