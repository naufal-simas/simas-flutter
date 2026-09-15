import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/core/network/network_info.dart';
import 'package:simas_mobile/core/network/token_refresh_interceptor.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_provider_dependencies.dart';

/// State untuk authentication session dengan Equatable
class AuthSessionState extends Equatable {
  final UserEntity? user;
  final bool isLoading;
  final bool isInitialized;

  const AuthSessionState({
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
  });

  /// Check if user is authenticated
  bool get isAuthenticated => user != null;

  /// Check if currently loading user data
  bool get isLoadingUser => isLoading && user == null;

  AuthSessionState copyWith({
    UserEntity? user,
    bool? isLoading,
    bool? isInitialized,
  }) {
    return AuthSessionState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  List<Object?> get props => [user, isLoading, isInitialized];
}

/// Notifier untuk authentication session state menggunakan Riverpod 3.x syntax
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    // Set callback untuk handle auth failure dari token refresh interceptor
    TokenRefreshInterceptor.setAuthFailureCallback(_onAuthFailure);

    // Trigger async check
    // ignore: unused_result
    _checkAuthStatus();
    // Return initial state - akan diupdate oleh _checkAuthStatus
    return const AuthSessionState(isLoading: true);
  }

  AuthRepository get _authRepository => ref.read(authRepositoryProvider);

  /// Callback yang dipanggil oleh TokenRefreshInterceptor ketika refresh token gagal
  void _onAuthFailure() {
    // Hapus semua auth data secara async
    // Gunakan ignorePatterns karena kita tidak bisa async di callback sinkron
    // ignore: discarded_futures
    _authRepository.clearAuth();
    // Reset state - user jadi null, isAuthenticated = false
    state = const AuthSessionState(isInitialized: true);
  }

  /// Cek status auth saat app di-load
  Future<void> _checkAuthStatus() async {
    // Check if we have a valid token
    final hasTokenResult = await _authRepository.hasValidToken();

    // If can't read storage, try to continue anyway
    final hasToken = hasTokenResult.fold(
      (_) => false,
      (hasToken) => hasToken,
    );

    if (!hasToken) {
      // Tidak ada token, user belum login
      if (ref.mounted) {
        state = const AuthSessionState(isInitialized: true);
      }
      return;
    }

    // Fast-path: Ambil cached user dari SecureStorage terlebih dahulu
    // agar session langsung aktif tanpa harus menunggu network request
    final cachedUserResult = await _authRepository.getUserFromStorage();
    final cachedUser = cachedUserResult.fold(
      (_) => null,
      (user) => user,
    );

    if (cachedUser != null && ref.mounted) {
      state = AuthSessionState(
        user: cachedUser,
        isLoading: false,
        isInitialized: true,
      );
    }

    // Sync/validasi data user terbaru dengan remote API jika terhubung internet
    final isConnected = await NetworkInfo.isConnected;
    if (!ref.mounted) return;

    // Re-check token validity
    final stillHasTokenResult = await _authRepository.hasValidToken();
    final stillHasToken = stillHasTokenResult.fold(
      (_) => false,
      (hasToken) => hasToken,
    );

    if (!stillHasToken) return;

    if (isConnected) {
      final userResult = await _authRepository.getCurrentUser();
      if (!ref.mounted) return;

      userResult.fold(
        (_) {
          // On failure, keep cached user if available, otherwise reset
          if (state.user == null) {
            state = const AuthSessionState(isInitialized: true);
          } else {
            state = state.copyWith(isLoading: false, isInitialized: true);
          }
        },
        (user) {
          state = AuthSessionState(
            user: user,
            isLoading: false,
            isInitialized: true,
          );
        },
      );
    } else if (cachedUser == null) {
      // Tidak ada internet dan tidak ada data user tersimpan
      if (ref.mounted) {
        state = const AuthSessionState(isInitialized: true);
      }
    } else {
      // Use cached user with offline mode
      if (ref.mounted) {
        state = state.copyWith(isLoading: false, isInitialized: true);
      }
    }
  }

  /// Set user setelah login berhasil
  void setUser(UserEntity user) {
    state = state.copyWith(user: user, isLoading: false, isInitialized: true);
  }

  /// Logout - hapus semua auth data dan reset state
  Future<void> logout() async {
    // Clear auth data (failure tidak perlu dihandle - logout tetap lanjut)
    await _authRepository.clearAuth();
    state = const AuthSessionState(isInitialized: true);
  }
}

/// Provider untuk AuthSessionNotifier - Global session state
final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
  AuthSessionNotifier.new,
);
