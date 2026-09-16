import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/auth/business/usecases/get_current_user_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_provider_dependencies.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_session_provider.dart';

/// State untuk login form dengan Equatable
class LoginFormState extends Equatable {
  final bool isLoading;
  final String? error;

  const LoginFormState({
    this.isLoading = false,
    this.error,
  });

  /// Check if form is ready for submission
  bool get canSubmit => !isLoading;

  /// Check if there's an error
  bool get hasError => error != null;

  LoginFormState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return LoginFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Reset error state (create new state without error)
  LoginFormState clearError() {
    return LoginFormState(
      isLoading: isLoading,
      error: null,
    );
  }

  @override
  List<Object?> get props => [isLoading, error];
}

/// Notifier untuk login form state dengan Either pattern
class LoginFormNotifier extends Notifier<LoginFormState> {
  @override
  LoginFormState build() {
    return const LoginFormState();
  }

  LoginUsecase get _loginUsecase => ref.read(loginUsecaseProvider);
  GetCurrentUserUsecase get _getCurrentUserUsecase =>
      ref.read(getCurrentUserUsecaseProvider);

  /// Login dengan identifier (email/phone) dan password
  /// Menggunakan Either.fold() untuk explicit error handling
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final params = LoginParams(
      identifier: identifier,
      password: password,
    );

    // Login akan save tokens ke storage
    final result = await _loginUsecase(params);

    // Gunakan fold untuk handle Either<Failure, AuthSessionEntity>
    return result.fold(
      (failure) {
        // Handle failure - login gagal
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return false;
      },
      (session) async {
        // Handle success - update session state dengan tokens
        // User belum ada dari login endpoint, akan diambil dari endpoint terpisah
        ref.read(authSessionProvider.notifier).setTokens(session.tokens);

        // Langsung fetch user data setelah login berhasil
        // Jika gagal fetch user, login tetap berhasil (tokens sudah tersimpan)
        // User akan diambil dari cache atau di-fetch saat app restart
        final userResult = await _getCurrentUserUsecase();
        userResult.fold(
          (_) {
            // Gagal fetch user - biarkan, tokens sudah tersimpan
            // User akan di-fetch lagi saat app restart
          },
          (user) {
            ref.read(authSessionProvider.notifier).setUser(user);
          },
        );

        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  /// Reset error state
  void clearError() {
    state = state.clearError();
  }

  /// Reset form state
  void reset() {
    state = const LoginFormState();
  }
}

/// Provider untuk LoginFormNotifier
final loginFormProvider =
    NotifierProvider<LoginFormNotifier, LoginFormState>(
  LoginFormNotifier.new,
);
