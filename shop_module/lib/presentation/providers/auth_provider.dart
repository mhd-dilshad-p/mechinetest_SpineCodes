import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/enums.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository repository;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthProvider({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<bool> login(String email, String password, String expectedRole) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await repository.login(email, password);
      final userId = credential.user?.uid;

      if (userId != null) {
        if (expectedRole == 'admin') {
          // Check if user is registered in the admins collection
          final adminDoc = await _firestore.collection('admins').doc(userId).get();
          if (!adminDoc.exists) {
            _error = "Access Denied: You do not have administrator privileges.";
            await repository.logout();
            _isLoading = false;
            notifyListeners();
            return false;
          }
          await repository.saveSession('admin', userId);
        } else {
          // For Shop App, check if shop exists and is active
          var shopDoc = await _firestore.collection('shops').doc(userId).get();
          
          // AUTO-CREATE for specific shop user
          if (!shopDoc.exists) {
            if (email.trim().toLowerCase() == 'dilshadgb750@gmail.com') {
              await _firestore.collection('shops').doc(userId).set({
                'shopName': 'Dilshad Garden',
                'ownerName': 'Dilshad',
                'email': email,
                'status': ShopStatus.active.name,
                'createdAt': FieldValue.serverTimestamp(),
              });
              shopDoc = await _firestore.collection('shops').doc(userId).get();
            } else {
              _error = "Shop not found. Please contact admin to register your shop.";
              await repository.logout();
              _isLoading = false;
              notifyListeners();
              return false;
            }
          }

          final status = shopDoc.data()?['status'];
          if (status == ShopStatus.blocked.name) {
            _error = "Your shop is blocked. Please contact admin.";
            await repository.logout();
            _isLoading = false;
            notifyListeners();
            return false;
          }

          await repository.saveSession('shop', userId, shopId: userId);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _error = e.message;
    } catch (e) {
      debugPrint("Login error: $e");
      _error = "Login failed: ${e.toString()}";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await repository.logout();
    notifyListeners();
  }

  bool get isLoggedIn => repository.isLoggedIn();
}
