import '../entities/shop.dart';

abstract class ShopRepository {
  Stream<List<Shop>> getShops();
  Future<void> addShop(Shop shop);
  Future<void> updateShop(Shop shop);
  Future<void> deleteShop(String id);
  Future<void> updateShopStatus(String id, bool isBlocked);
}
