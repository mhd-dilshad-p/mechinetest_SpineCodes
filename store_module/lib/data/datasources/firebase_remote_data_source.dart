import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseRemoteDataSource {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  FirebaseRemoteDataSource({
    required this.auth,
    required this.firestore,
  });

  // Auth methods
  Future<UserCredential> login(String email, String password) async {
    return await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() async {
    await auth.signOut();
  }

  // Firestore Collections
  CollectionReference get vegetables => firestore.collection('vegetables');
  CollectionReference get shops => firestore.collection('shops');
  CollectionReference get orders => firestore.collection('orders');
}
