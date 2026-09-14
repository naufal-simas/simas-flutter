import 'package:simas_mobile/core/storage/secure_storage.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/respositories/auth_repository.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';
import 'package:simas_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:simas_mobile/features/auth/data/models/user_model.dart';

/// Implementasi AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserEntity> login({required LoginParams params}) async {
    final user = await remoteDataSource.login(
      username: params.identifier,
      password: params.password,
    );

    // Simpan token dan user data
    await Future.wait([
      saveAuthTokens(
        accessToken: user.accessToken,
        refreshToken: user.refreshToken,
      ),
      saveUserToStorage(user),
    ]);

    return user;
  }

  @override
  Future<UserEntity> getCurrentUser() async {
    final user = await remoteDataSource.getCurrentUser();
    // Update user data di storage
    await saveUserToStorage(user);
    return user;
  }

  @override
  Future<UserEntity?> getUserFromStorage() async {
    final userData = await SecureStorage.getMap(SecureStorageKeys.userData);
    if (userData == null) return null;
    return UserModel.fromJson(userData);
  }

  @override
  Future<void> saveUserToStorage(UserEntity user) async {
    final userModel = UserModel(
      id: user.id,
      username: user.username,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      gender: user.gender,
      image: user.image,
      accessToken: user.accessToken,
      refreshToken: user.refreshToken,
    );
    await SecureStorage.setMap(SecureStorageKeys.userData, userModel.toJson());
  }

  @override
  Future<void> saveAuthTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      SecureStorage.setString(SecureStorageKeys.accessToken, accessToken),
      SecureStorage.setString(SecureStorageKeys.refreshToken, refreshToken),
    ]);
  }

  @override
  Future<void> clearAuth() async {
    await Future.wait([
      SecureStorage.remove(SecureStorageKeys.accessToken),
      SecureStorage.remove(SecureStorageKeys.refreshToken),
      SecureStorage.remove(SecureStorageKeys.userData),
    ]);
  }
}
