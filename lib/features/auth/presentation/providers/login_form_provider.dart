import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

    // Login akan save token dan user data ke storage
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
      (session) {
        // Handle success - update session state dengan user yang baru login
        ref.read(authSessionProvider.notifier).setUser(session.user);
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
