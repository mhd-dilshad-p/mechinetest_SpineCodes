import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_remote_data_source.dart';
import '../datasources/local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<UserCredential> login(String email, String password) async {
    return await remoteDataSource.login(email, password);
  }

  @override
  Future<void> logout() async {
    await remoteDataSource.logout();
    await localDataSource.clear();
  }

  @override
  Future<void> saveSession(String role, String userId, {String? shopId}) async {
    await localDataSource.saveLoginState(true, role, userId, shopId: shopId);
  }

  @override
  bool isLoggedIn() => localDataSource.isLoggedIn();

  @override
  String? getUserId() => localDataSource.getUserId();

  @override
  String? getShopId() => localDataSource.getShopId();
}
