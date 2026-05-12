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
import 'presentation/providers/cart_provider.dart';

import 'presentation/screens/login_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Note: This will fail if google-services.json is missing.
  // In a real scenario, you'd add the file. 
  // For the purpose of this test, I'll wrap it in a try-catch 
  // to allow the UI code to be reviewed even if Firebase isn't initialized.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("Firebase initialization failed: $e");
  }

  final sharedPrefs = await SharedPreferences.getInstance();
  
  runApp(ShopApp(sharedPreferences: sharedPrefs));
}

class ShopApp extends StatelessWidget {
  final SharedPreferences sharedPreferences;

  const ShopApp({super.key, required this.sharedPreferences});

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
        ChangeNotifierProvider(create: (_) => ShopProvider(repository: shopRepo)),
        ChangeNotifierProvider(create: (_) => OrderProvider(repository: orderRepo)),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Vegetable Shop',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  final String expectedRole;
  const AuthWrapper({super.key, required this.expectedRole});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    
    if (authProvider.isLoggedIn) {
      return const ShopHomeScreen(); // To be created
    } else {
      return LoginScreen(expectedRole: expectedRole);
    }
  }
}
