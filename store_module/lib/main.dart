import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

import 'core/app_theme.dart';
import 'data/datasources/firebase_remote_data_source.dart';
import 'data/datasources/local_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/vegetable_repository_impl.dart';
import 'data/repositories/shop_repository_impl.dart';
import 'data/repositories/order_repository_impl.dart';

import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/vegetable_provider.dart';
import 'presentation/providers/shop_provider.dart';
import 'presentation/providers/order_provider.dart';

import 'presentation/screens/login_screen.dart';
import 'presentation/screens/admin_dashboard.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("Firebase initialization failed: $e");
  }

  final sharedPrefs = await SharedPreferences.getInstance();
  
  runApp(StoreApp(sharedPreferences: sharedPrefs));
}

class StoreApp extends StatelessWidget {
  final SharedPreferences sharedPreferences;

  const StoreApp({super.key, required this.sharedPreferences});

  @override
  Widget build(BuildContext context) {
    // Firebase is now configured via flutterfire configure
    final firebaseDataSource = FirebaseRemoteDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    );
    final localDataSource = LocalDataSource(sharedPreferences);

    final authRepo = AuthRepositoryImpl(
      remoteDataSource: firebaseDataSource,
      localDataSource: localDataSource,
    );
    final vegRepo = VegetableRepositoryImpl(remoteDataSource: firebaseDataSource);
    final shopRepo = ShopRepositoryImpl(remoteDataSource: firebaseDataSource);
    final orderRepo = OrderRepositoryImpl(remoteDataSource: firebaseDataSource);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(repository: authRepo)),
        ChangeNotifierProvider(create: (_) => VegetableProvider(repository: vegRepo)..fetchVegetables()),
        ChangeNotifierProvider(create: (_) => ShopProvider(repository: shopRepo)..fetchShops()),
        ChangeNotifierProvider(create: (_) => OrderProvider(repository: orderRepo)..fetchOrders()),
      ],
      child: MaterialApp(
        title: 'Vegetable Store Admin',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
      ),
    );
  }
}

// AuthWrapper moved to auth_wrapper.dart
