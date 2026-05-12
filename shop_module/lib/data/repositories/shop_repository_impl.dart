import '../../core/enums.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/firebase_remote_data_source.dart';
import '../models/shop_model.dart';

class ShopRepositoryImpl implements ShopRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  ShopRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<Shop>> getShops() {
    return remoteDataSource.shops
        .orderBy('createdDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ShopModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  @override
  Future<void> addShop(Shop shop) async {
    final model = ShopModel(
      id: shop.id,
      shopName: shop.shopName,
      ownerName: shop.ownerName,
      email: shop.email,
      phoneNumber: shop.phoneNumber,
      address: shop.address,
      status: shop.status,
      createdDate: shop.createdDate,
    );
    // Note: Shop ID should match the Auth User ID if we want them to login
    await remoteDataSource.shops.doc(shop.id).set(model.toMap());
  }

  @override
  Future<void> updateShop(Shop shop) async {
    final model = ShopModel(
      id: shop.id,
      shopName: shop.shopName,
      ownerName: shop.ownerName,
      email: shop.email,
      phoneNumber: shop.phoneNumber,
      address: shop.address,
      status: shop.status,
      createdDate: shop.createdDate,
    );
    await remoteDataSource.shops.doc(shop.id).update(model.toMap());
  }

  @override
  Future<void> deleteShop(String id) async {
    await remoteDataSource.shops.doc(id).delete();
  }

  @override
  Future<void> updateShopStatus(String id, bool isBlocked) async {
    await remoteDataSource.shops.doc(id).update({
      'status': isBlocked ? ShopStatus.blocked.toString().split('.').last : ShopStatus.active.toString().split('.').last,
    });
  }
}
