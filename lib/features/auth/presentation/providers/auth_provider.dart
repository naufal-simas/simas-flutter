import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/network/network_info.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/respositories/auth_repository.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';
import 'package:simas_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:simas_mobile/features/auth/data/repositories/auth_repository_impl.dart';

/// Provider untuk AuthRemoteDataSource
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl();
});

/// Provider untuk AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: dataSource);
});

/// Provider untuk LoginUsecase
final loginUsecaseProvider = Provider<LoginUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginUsecase(repository);
});

/// State untuk authentication
class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isInitialized = false,
  });

  final UserEntity? user;
  final bool isLoading;
  final String? error;
  final bool isInitialized;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserEntity? user,
    bool? isLoading,
    String? error,
    bool? isInitialized,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

/// Notifier untuk authentication state menggunakan Riverpod 3.x syntax
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Langsung trigger async check
    // ignore: unused_result
    _checkAuthStatus();
    // Return initial state - akan diupdate oleh _checkAuthStatus
    return const AuthState(isLoading: true);
  }

  AuthRepository get _authRepository => ref.read(authRepositoryProvider);
  LoginUsecase get _loginUsecase => ref.read(loginUsecaseProvider);

  /// Cek status auth saat app di-load
  Future<void> _checkAuthStatus() async {
    final accessToken = await SecureStorage.getString(SecureStorageKeys.accessToken);

    if (accessToken == null || accessToken.isEmpty) {
      // Tidak ada token, user belum login
      state = state.copyWith(isLoading: false, isInitialized: true);
      return;
    }

    try {
      final isConnected = await NetworkInfo.isConnected;

      if (isConnected) {
        // Ada internet, fetch dari API
        final user = await _authRepository.getCurrentUser();
        state = state.copyWith(
          user: user,
          isLoading: false,
          isInitialized: true,
        );
      } else {
        // Tidak ada internet, ambil dari storage
        final cachedUser = await _authRepository.getUserFromStorage();
        state = state.copyWith(
          user: cachedUser,
          isLoading: false,
          isInitialized: true,
        );
      }
    } catch (e) {
      // Gagal fetch, coba dari storage
      final cachedUser = await _authRepository.getUserFromStorage();
      state = state.copyWith(
        user: cachedUser,
        isLoading: false,
        isInitialized: true,
      );
    }
  }

  /// Login dengan identifier (email/phone) dan password
  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final params = LoginParams(
        identifier: identifier,
        password: password,
      );

      // Login akan save token dan user data ke storage
      final user = await _loginUsecase(params);

      state = state.copyWith(
        user: user,
        isLoading: false,
      );
    } on ServerException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Login failed: $e',
      );
    }
  }

  /// Logout - hapus semua auth data dan reset state
  Future<void> logout() async {
    await _authRepository.clearAuth();
    state = const AuthState(isInitialized: true);
  }

  /// Reset error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider untuk AuthNotifier
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
