import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';
import 'package:simas_mobile/features/auth/business/usecases/complete_google_oauth_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/get_current_user_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_with_google_usecase.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_provider_dependencies.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_session_provider.dart';

/// Result dari login with Google
sealed class LoginWithGoogleResult {
  const LoginWithGoogleResult();
}

/// Login berhasil - user sudah punya akun
class LoginWithGoogleSuccess extends LoginWithGoogleResult {
  const LoginWithGoogleSuccess();
}

/// User baru perlu registrasi
class LoginWithGoogleNeedsRegistration extends LoginWithGoogleResult {
  final String googleName;
  final String googleEmail;
  final String tempUserId;
  const LoginWithGoogleNeedsRegistration({
    required this.googleName,
    required this.googleEmail,
    required this.tempUserId,
  });
}

/// Login gagal
class LoginWithGoogleFailure extends LoginWithGoogleResult {
  final String message;
  const LoginWithGoogleFailure(this.message);
}

/// State untuk login SSO dengan Google
class LoginSsoFormState extends Equatable {
  final bool isLoading;
  final String? error;
  final bool isGoogleSigningIn;
  final String? googleError;

  const LoginSsoFormState({
    this.isLoading = false,
    this.error,
    this.isGoogleSigningIn = false,
    this.googleError,
  });

  /// Check if form is ready for submission
  bool get canSubmit => !isLoading && !isGoogleSigningIn;

  /// Check if there's an error
  bool get hasError => error != null || googleError != null;

  /// Get current error message
  String? get errorMessage => googleError ?? error;

  LoginSsoFormState copyWith({
    bool? isLoading,
    String? error,
    bool? isGoogleSigningIn,
    String? googleError,
  }) {
    return LoginSsoFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isGoogleSigningIn: isGoogleSigningIn ?? this.isGoogleSigningIn,
      googleError: googleError,
    );
  }

  /// Reset error state (create new state without error)
  LoginSsoFormState clearError() {
    return LoginSsoFormState(
      isLoading: isLoading,
      error: null,
      isGoogleSigningIn: isGoogleSigningIn,
      googleError: null,
    );
  }

  @override
  List<Object?> get props => [isLoading, error, isGoogleSigningIn, googleError];
}

/// Notifier untuk login SSO dengan Google
class LoginSsoFormNotifier extends Notifier<LoginSsoFormState> {
  @override
  LoginSsoFormState build() {
    return const LoginSsoFormState();
  }

  LoginWithGoogleUsecase get _loginWithGoogleUsecase =>
      ref.read(loginWithGoogleUsecaseProvider);

  CompleteGoogleOAuthUsecase get _completeGoogleOAuthUsecase =>
      ref.read(completeGoogleOAuthUsecaseProvider);

  GetCurrentUserUsecase get _getCurrentUserUsecase =>
      ref.read(getCurrentUserUsecaseProvider);

  /// Login dengan Google
  /// Returns:
  /// - LoginWithGoogleSuccess: Jika login berhasil (status 200)
  /// - LoginWithGoogleNeedsRegistration: Jika user baru (status 202)
  /// - LoginWithGoogleFailure: Jika gagal (error)
  Future<LoginWithGoogleResult> loginWithGoogle({
    required String googleToken,
    required String googleName,
    required String googleEmail,
  }) async {
    state = state.copyWith(isGoogleSigningIn: true, googleError: null);

    final params = LoginWithGoogleParams(
      googleToken: googleToken,
      googleName: googleName,
      googleEmail: googleEmail,
    );

    final result = await _loginWithGoogleUsecase(params);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isGoogleSigningIn: false,
          error: failure.message,
        );
        return LoginWithGoogleFailure(failure.message);
      },
      (oauthResult) async {
        state = state.copyWith(isGoogleSigningIn: false);

        if (oauthResult is GoogleOAuthSuccess) {
          // User sudah punya akun - login berhasil
          // Tokens sudah di-cache di repository
          final tokens = oauthResult.tokens;

          // Fetch user data
          final userResult = await _getCurrentUserUsecase();

          userResult.fold(
            (_) {
              // Gagal fetch user - set tokens saja, user bisa null
              ref.read(authSessionProvider.notifier).setTokens(tokens);
            },
            (user) {
              // Set tokens dan user bersamaan untuk hindari multiple rebuild
              ref.read(authSessionProvider.notifier).setSessionWithUser(
                tokens: tokens,
                user: user,
              );
            },
          );

          return const LoginWithGoogleSuccess();
        } else if (oauthResult is GoogleOAuthNeedsRegistration) {
          // User baru perlu registrasi
          return LoginWithGoogleNeedsRegistration(
            googleName: oauthResult.googleName,
            googleEmail: oauthResult.googleEmail,
            tempUserId: oauthResult.response.tempUserId,
          );
        }

        return const LoginWithGoogleFailure('Response tidak valid');
      },
    );
  }

  /// Complete Google OAuth registration
  /// Returns true jika berhasil
  Future<bool> completeGoogleOAuth({
    required String tempUserId,
    required String noWhatsapp,
    required String namaLengkap,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final params = CompleteGoogleOAuthParams(
      tempUserId: tempUserId,
      noWhatsapp: noWhatsapp,
      namaLengkap: namaLengkap,
    );

    final result = await _completeGoogleOAuthUsecase(params);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return false;
      },
      (session) async {
        // Tokens sudah di-cache di repository
        final tokens = session.tokens;

        // Fetch user data
        final userResult = await _getCurrentUserUsecase();

        userResult.fold(
          (_) {
            // Gagal fetch user - set tokens saja
            ref.read(authSessionProvider.notifier).setTokens(tokens);
          },
          (user) {
            // Set tokens dan user bersamaan untuk hindari multiple rebuild
            ref.read(authSessionProvider.notifier).setSessionWithUser(
              tokens: tokens,
              user: user,
            );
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
    state = const LoginSsoFormState();
  }
}

/// Provider untuk LoginSsoFormNotifier
final loginSsoFormProvider =
    NotifierProvider<LoginSsoFormNotifier, LoginSsoFormState>(
  LoginSsoFormNotifier.new,
);
