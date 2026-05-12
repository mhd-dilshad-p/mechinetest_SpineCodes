import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Future<UserCredential> login(String email, String password);
  Future<void> logout();
  Future<void> saveSession(String role, String userId, {String? shopId});
  bool isLoggedIn();
  String? getUserId();
  String? getShopId();
}
