import '../../core/enums.dart';
import '../../domain/entities/shop.dart';

class ShopModel extends Shop {
  ShopModel({
    required super.id,
    required super.shopName,
    required super.ownerName,
    required super.email,
    required super.phoneNumber,
    required super.address,
    required super.status,
    required super.createdDate,
  });

  factory ShopModel.fromMap(Map<String, dynamic> map, String id) {
    return ShopModel(
      id: id,
      shopName: map['shopName'] ?? '',
      ownerName: map['ownerName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      status: ShopStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ShopStatus.active,
      ),
      createdDate: map['createdDate'] != null
          ? DateTime.parse(map['createdDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shopName': shopName,
      'ownerName': ownerName,
      'email': email,
      'phoneNumber': phoneNumber,
      'address': address,
      'status': status.name,
      'createdDate': createdDate.toIso8601String(),
    };
  }
}
