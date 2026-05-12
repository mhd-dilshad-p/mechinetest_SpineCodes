import 'package:flutter/material.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';

class ShopProvider with ChangeNotifier {
  final ShopRepository repository;

  ShopProvider({required this.repository});

  List<Shop> _shops = [];
  List<Shop> get shops => _shops;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void fetchShops() {
    _isLoading = true;
    repository.getShops().listen((data) {
      _shops = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addShop(Shop shop) async {
    await repository.addShop(shop);
  }

  Future<void> updateShop(Shop shop) async {
    await repository.updateShop(shop);
  }

  Future<void> deleteShop(String id) async {
    await repository.deleteShop(id);
  }

  Future<void> toggleShopStatus(String id, bool currentIsBlocked) async {
    await repository.updateShopStatus(id, !currentIsBlocked);
  }
}
