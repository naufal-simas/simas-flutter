import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';
import 'package:simas_mobile/features/auth/data/models/auth_token_model.dart';
import 'package:simas_mobile/features/auth/data/models/user_model.dart';

/// Data source untuk autentikasi dari local storage
abstract class AuthLocalDataSource {
  /// Get tokens dari storage
  Future<AuthTokenModel?> getTokens();

  /// Save tokens ke storage
  Future<void> saveTokens(AuthTokenModel tokens);

  /// Get user dari storage
  Future<UserModel?> getUser();

  /// Save user ke storage
  Future<void> saveUser(UserModel user);

  /// Clear semua auth data
  Future<void> clearAuth();

  /// Check apakah ada token valid
  Future<bool> hasValidToken();
}

/// Implementasi AuthLocalDataSource menggunakan SecureStorage
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  @override
  Future<AuthTokenModel?> getTokens() async {
    try {
      final tokensData = await SecureStorage.getMap(SecureStorageKeys.authTokens);
      if (tokensData == null) return null;
      return AuthTokenModel.fromJson(tokensData);
    } catch (e) {
      throw CacheException('Failed to get tokens from storage: $e');
    }
  }

  @override
  Future<void> saveTokens(AuthTokenModel tokens) async {
    try {
      await SecureStorage.setMap(SecureStorageKeys.authTokens, tokens.toJson());
    } catch (e) {
      throw CacheException('Failed to save tokens to storage: $e');
    }
  }

  @override
  Future<UserModel?> getUser() async {
    try {
      final userData = await SecureStorage.getMap(SecureStorageKeys.userData);
      if (userData == null) return null;
      return UserModel.fromJson(userData);
    } catch (e) {
      throw CacheException('Failed to get user from storage: $e');
    }
  }

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      await SecureStorage.setMap(SecureStorageKeys.userData, user.toJson());
    } catch (e) {
      throw CacheException('Failed to save user to storage: $e');
    }
  }

  @override
  Future<void> clearAuth() async {
    try {
      await Future.wait([
        SecureStorage.remove(SecureStorageKeys.authTokens),
        SecureStorage.remove(SecureStorageKeys.userData),
      ]);
    } catch (e) {
      throw CacheException('Failed to clear auth data: $e');
    }
  }

  @override
  Future<bool> hasValidToken() async {
    try {
      final tokens = await getTokens();
      return tokens?.isValid ?? false;
    } catch (e) {
      throw CacheException('Failed to check token validity: $e');
    }
  }
}
