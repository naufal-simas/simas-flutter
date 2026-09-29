import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_session_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_token_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/google_oauth_response_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/register_response_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/resend_otp_response_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';

/// Result dari login with Google
/// Bisa berupa tokens (sukses) atau temp user data (butuh registrasi)
sealed class GoogleOAuthResult {
  const GoogleOAuthResult();
}

/// Sukses login - user sudah punya akun
class GoogleOAuthSuccess extends GoogleOAuthResult {
  final AuthTokenEntity tokens;
  const GoogleOAuthSuccess(this.tokens);
}

/// Butuh registrasi - user baru pertama kali login dengan Google
class GoogleOAuthNeedsRegistration extends GoogleOAuthResult {
  final GoogleOAuthResponseEntity response;
  final String googleName;
  final String googleEmail;
  const GoogleOAuthNeedsRegistration({
    required this.response,
    required this.googleName,
    required this.googleEmail,
  });
}

/// Repository interface untuk autentikasi
/// Menggunakan Either pattern untuk explicit error handling
abstract class AuthRepository {
  /// Login dengan identifier (email/phone) dan password
  /// Returns Either dengan ServerFailure atau AuthSessionEntity (tokens only)
  Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params});

  /// Get current user dari API
  /// Returns Either dengan Failure atau UserEntity
  Future<Either<Failure, UserEntity>> getCurrentUser();

  /// Get user dari storage (offline fallback)
  /// Returns Either dengan CacheFailure atau UserEntity (nullable)
  Future<Either<Failure, UserEntity?>> getUserFromStorage();

  /// Get tokens dari storage sebagai structured object
  /// Returns Either dengan CacheFailure atau AuthTokenEntity (nullable)
  Future<Either<Failure, AuthTokenEntity?>> getTokensFromStorage();

  /// Cek apakah ada token yang tersimpan
  /// Returns Either dengan CacheFailure atau bool
  Future<Either<Failure, bool>> hasValidToken();

  /// Hapus semua auth data saat logout
  /// Returns Either dengan CacheFailure atau void
  Future<Either<Failure, void>> clearAuth();

  /// Register akun baru wali murid
  /// Returns Either dengan Failure atau RegisterResponseEntity
  Future<Either<Failure, RegisterResponseEntity>> register({
    required String namaLengkap,
    required String email,
    required String noWhatsapp,
    required String password,
    required String confirmPassword,
    required bool setujuiKebijakan,
  });

  /// Verify OTP untuk aktivasi akun
  /// Returns Either dengan Failure atau AuthSessionEntity (karena langsung login)
  Future<Either<Failure, AuthSessionEntity>> verifyOtp({
    required String email,
    required String otpCode,
  });

  /// Request kirim ulang OTP
  /// Returns Either dengan Failure atau ResendOtpResponseEntity
  Future<Either<Failure, ResendOtpResponseEntity>> resendOtp({
    required String email,
  });

  /// Login dengan Google OAuth
  /// Returns Either dengan Failure atau GoogleOAuthResult
  /// - GoogleOAuthSuccess: User sudah punya akun, tokens sudah di-cache
  /// - GoogleOAuthNeedsRegistration: User baru perlu registrasi
  Future<Either<Failure, GoogleOAuthResult>> loginWithGoogle({
    required String googleToken,
    required String googleName,
    required String googleEmail,
  });

  /// Complete Google OAuth registration
  /// Returns Either dengan Failure atau AuthSessionEntity
  Future<Either<Failure, AuthSessionEntity>> completeGoogleOAuth({
    required String tempUserId,
    required String noWhatsapp,
    required String namaLengkap,
  });

  /// Logout - call API untuk invalidate tokens, lalu clear local storage
  /// Returns Either dengan void (success) atau Failure
  Future<Either<Failure, void>> logout();
}
