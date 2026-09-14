import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';

/// Repository interface untuk autentikasi
abstract class AuthRepository {
  /// Login dengan username dan password
  Future<UserEntity> login({required LoginParams params});

  /// Get current user dari API
  Future<UserEntity> getCurrentUser();

  /// Get user dari storage (offline fallback)
  Future<UserEntity?> getUserFromStorage();

  /// Simpan user data ke storage
  Future<void> saveUserToStorage(UserEntity user);

  /// Simpan token setelah login berhasil
  Future<void> saveAuthTokens({
    required String accessToken,
    required String refreshToken,
  });

  /// Hapus semua auth data saat logout
  Future<void> clearAuth();
}
