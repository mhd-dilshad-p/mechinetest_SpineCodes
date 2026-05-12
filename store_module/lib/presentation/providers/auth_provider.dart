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
          
          // MASTER BYPASS: Allow specific master email to access even if doc doesn't exist
          if (!adminDoc.exists) {
            if (email.trim().toLowerCase() == 'admin@plantlets.com') {
              // Auto-create admin doc for master account
              await _firestore.collection('admins').doc(userId).set({
                'email': email,
                'role': 'admin',
                'createdAt': FieldValue.serverTimestamp(),
              });
            } else {
              _error = "Access Denied: You do not have administrator privileges.";
              await repository.logout();
              _isLoading = false;
              notifyListeners();
              return false;
            }
          }
          await repository.saveSession('admin', userId);
        } else {
          // For Shop App, check if shop exists and is active
          final shopDoc = await _firestore.collection('shops').doc(userId).get();
          if (!shopDoc.exists) {
            _error = "Shop not found";
            await repository.logout();
            _isLoading = false;
            notifyListeners();
            return false;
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
      _error = "An error occurred. Please try again.";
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
