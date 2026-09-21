import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/auth/business/usecases/register_usecase.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_provider_dependencies.dart';

/// State untuk register form dengan Equatable
class RegisterFormState extends Equatable {
  final bool isLoading;
  final String? error;
  final String? successEmail;
  final int? expiresIn;

  const RegisterFormState({
    this.isLoading = false,
    this.error,
    this.successEmail,
    this.expiresIn,
  });

  /// Check if form is ready for submission
  bool get canSubmit => !isLoading;

  /// Check if there's an error
  bool get hasError => error != null;

  /// Check if registration was successful
  bool get isSuccess => successEmail != null;

  RegisterFormState copyWith({
    bool? isLoading,
    String? error,
    String? successEmail,
    int? expiresIn,
  }) {
    return RegisterFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successEmail: successEmail,
      expiresIn: expiresIn,
    );
  }

  /// Reset to initial state
  RegisterFormState reset() {
    return const RegisterFormState();
  }

  /// Clear error only
  RegisterFormState clearError() {
    return RegisterFormState(
      isLoading: isLoading,
      error: null,
      successEmail: successEmail,
      expiresIn: expiresIn,
    );
  }

  @override
  List<Object?> get props => [isLoading, error, successEmail, expiresIn];
}

/// Notifier untuk register form state dengan Either pattern
class RegisterFormNotifier extends Notifier<RegisterFormState> {
  @override
  RegisterFormState build() {
    return const RegisterFormState();
  }

  RegisterUsecase get _registerUsecase => ref.read(registerUsecaseProvider);

  /// Register dengan data user baru
  /// Menggunakan Either.fold() untuk explicit error handling
  Future<bool> register({
    required String namaLengkap,
    required String email,
    required String noWhatsapp,
    required String password,
    required String confirmPassword,
    required bool setujuiKebijakan,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final params = RegisterParams(
      namaLengkap: namaLengkap,
      email: email,
      noWhatsapp: noWhatsapp,
      password: password,
      confirmPassword: confirmPassword,
      setujuiKebijakan: setujuiKebijakan,
    );

    final result = await _registerUsecase(params);

    return result.fold(
      (failure) {
        // Handle failure - registration gagal
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return false;
      },
      (response) {
        // Handle success - registration berhasil, OTP sent
        state = state.copyWith(
          isLoading: false,
          successEmail: response.email,
          expiresIn: response.expiresIn,
        );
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
    state = state.reset();
  }
}

/// Provider untuk RegisterFormNotifier
final registerFormProvider =
    NotifierProvider<RegisterFormNotifier, RegisterFormState>(
  RegisterFormNotifier.new,
);
