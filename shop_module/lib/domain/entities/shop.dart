import '../../core/enums.dart';

class Shop {
  final String id;
  final String shopName;
  final String ownerName;
  final String email;
  final String phoneNumber;
  final String address;
  final ShopStatus status;
  final DateTime createdDate;

  Shop({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.status,
    required this.createdDate,
  });

  bool get isActive => status == ShopStatus.active;
}
