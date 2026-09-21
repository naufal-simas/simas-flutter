import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/auth/business/usecases/get_current_user_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/resend_otp_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/verify_otp_usecase.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_provider_dependencies.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_session_provider.dart';

/// State untuk OTP form dengan Equatable
class OtpFormState extends Equatable {
  final bool isLoading;
  final String? error;
  final bool isVerified;
  final String? email;
  final int? expiresIn;
  final bool isResending;
  final String? resendMessage;
  final int resendCount;

  const OtpFormState({
    this.isLoading = false,
    this.error,
    this.isVerified = false,
    this.email,
    this.expiresIn,
    this.isResending = false,
    this.resendMessage,
    this.resendCount = 0,
  });

  /// Check if form is ready for submission
  bool get canSubmit => !isLoading && !isResending;

  /// Check if there's an error
  bool get hasError => error != null;

  /// Check if OTP was verified successfully
  bool get isSuccess => isVerified;

  OtpFormState copyWith({
    bool? isLoading,
    String? error,
    bool? isVerified,
    String? email,
    int? expiresIn,
    bool? isResending,
    String? resendMessage,
    int? resendCount,
  }) {
    return OtpFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isVerified: isVerified ?? this.isVerified,
      email: email ?? this.email,
      expiresIn: expiresIn ?? this.expiresIn,
      isResending: isResending ?? this.isResending,
      resendMessage: resendMessage,
      resendCount: resendCount ?? this.resendCount,
    );
  }

  /// Reset to initial state
  OtpFormState reset() {
    return const OtpFormState();
  }

  /// Clear error only
  OtpFormState clearError() {
    return OtpFormState(
      isLoading: isLoading,
      error: null,
      isVerified: isVerified,
      email: email,
      expiresIn: expiresIn,
      isResending: isResending,
      resendMessage: null,
      resendCount: resendCount,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        error,
        isVerified,
        email,
        expiresIn,
        isResending,
        resendMessage,
        resendCount,
      ];
}

/// Notifier untuk OTP form state dengan Either pattern
class OtpFormNotifier extends Notifier<OtpFormState> {
  @override
  OtpFormState build() {
    return const OtpFormState();
  }

  VerifyOtpUsecase get _verifyOtpUsecase =>
      ref.read(verifyOtpUsecaseProvider);
  ResendOtpUsecase get _resendOtpUsecase =>
      ref.read(resendOtpUsecaseProvider);
  GetCurrentUserUsecase get _getCurrentUserUsecase =>
      ref.read(getCurrentUserUsecaseProvider);

  /// Set email dari route parameter
  void setEmail(String email) {
    state = state.copyWith(email: email);
  }

  /// Set expiresIn dari route parameter
  void setExpiresIn(int expiresIn) {
    state = state.copyWith(expiresIn: expiresIn);
  }

  /// Get masked email untuk display
  String getMaskedEmail() {
    final email = state.email;
    if (email == null || email.isEmpty) return '';

    final parts = email.split('@');
    if (parts.length != 2) return email;

    final local = parts[0];
    final domain = parts[1];
    if (local.isEmpty) return email;

    return '${local[0]}***@$domain';
  }

  /// Verify OTP yang dimasukkan user
  /// Menggunakan Either.fold() untuk explicit error handling
  Future<bool> verifyOtp(String otpCode) async {
    final email = state.email;
    if (email == null || email.isEmpty) {
      state = state.copyWith(error: 'Email tidak ditemukan. Silakan registrasi ulang.');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final params = VerifyOtpParams(
      email: email,
      otpCode: otpCode.toUpperCase(),
    );

    final result = await _verifyOtpUsecase(params);

    return result.fold(
      (failure) {
        // Handle failure - OTP verification gagal
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return false;
      },
      (session) async {
        // Handle success - update session state dengan tokens
        ref.read(authSessionProvider.notifier).setTokens(session.tokens);

        // Langsung fetch user data setelah verifikasi OTP berhasil
        // Jika gagal fetch user, verifikasi tetap berhasil (tokens sudah tersimpan)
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

        state = state.copyWith(
          isLoading: false,
          isVerified: true,
        );
        return true;
      },
    );
  }

  /// Request kirim ulang OTP
  Future<bool> resendOtp() async {
    final email = state.email;
    if (email == null || email.isEmpty) {
      state = state.copyWith(
        isResending: false,
        error: 'Email tidak ditemukan. Silakan registrasi ulang.',
      );
      return false;
    }

    state = state.copyWith(isResending: true, error: null, resendMessage: null);

    final params = ResendOtpParams(email: email);

    final result = await _resendOtpUsecase(params);

    return result.fold(
      (failure) {
        // Handle failure - resend OTP gagal
        state = state.copyWith(
          isResending: false,
          error: failure.message,
        );
        return false;
      },
      (response) {
        // Handle success - OTP berhasil dikirim ulang
        state = state.copyWith(
          isResending: false,
          expiresIn: response.expiresIn,
          resendMessage: 'Kode verifikasi berhasil dikirim ulang.',
          resendCount: state.resendCount + 1,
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

/// Provider untuk OtpFormNotifier
final otpFormProvider = NotifierProvider<OtpFormNotifier, OtpFormState>(
  OtpFormNotifier.new,
);
