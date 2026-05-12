import 'package:shared_preferences/shared_preferences.dart';

class LocalDataSource {
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserRole = 'user_role'; // 'admin' or 'shop'
  static const String keyUserId = 'user_id';
  static const String keyShopId = 'shop_id';

  final SharedPreferences sharedPreferences;

  LocalDataSource(this.sharedPreferences);

  Future<void> saveLoginState(bool isLoggedIn, String role, String userId, {String? shopId}) async {
    await sharedPreferences.setBool(keyIsLoggedIn, isLoggedIn);
    await sharedPreferences.setString(keyUserRole, role);
    await sharedPreferences.setString(keyUserId, userId);
    if (shopId != null) {
      await sharedPreferences.setString(keyShopId, shopId);
    }
  }

  bool isLoggedIn() {
    return sharedPreferences.getBool(keyIsLoggedIn) ?? false;
  }

  String? getUserRole() {
    return sharedPreferences.getString(keyUserRole);
  }

  String? getUserId() {
    return sharedPreferences.getString(keyUserId);
  }

  String? getShopId() {
    return sharedPreferences.getString(keyShopId);
  }

  Future<void> clear() async {
    await sharedPreferences.clear();
  }
}
