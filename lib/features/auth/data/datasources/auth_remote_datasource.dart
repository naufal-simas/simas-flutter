import 'package:dio/dio.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/network/api_client.dart';
import 'package:simas_mobile/features/auth/data/models/auth_token_model.dart';
import 'package:simas_mobile/features/auth/data/models/google_oauth_response_model.dart';
import 'package:simas_mobile/features/auth/data/models/register_response_model.dart';
import 'package:simas_mobile/features/auth/data/models/resend_otp_response_model.dart';
import 'package:simas_mobile/features/auth/data/models/user_model.dart';

/// Data source untuk autentikasi dari remote API
abstract class AuthRemoteDataSource {
  /// Login dengan identifier (email/phone) dan password, returns tokens
  Future<AuthTokenModel> login({
    required String identifier,
    required String password,
  });

  /// Login dengan Google OAuth token
  /// Returns AuthTokenModel jika sukses (200) atau GoogleOAuthResponseModel jika butuh registrasi (202)
  Future<(AuthTokenModel?, GoogleOAuthResponseModel?)> loginWithGoogle({
    required String googleToken,
  });

  /// Complete Google OAuth registration
  /// Returns AuthTokenModel setelah registrasi selesai
  Future<AuthTokenModel> completeGoogleOAuth({
    required String tempUserId,
    required String noWhatsapp,
    required String namaLengkap,
  });

  /// Get current authenticated user dari endpoint /api/v1/auth/me
  Future<UserModel> getCurrentUser();

  /// Register akun baru wali murid
  /// Returns RegisterResponseModel dengan message dan email
  Future<RegisterResponseModel> register({
    required String namaLengkap,
    required String email,
    required String noWhatsapp,
    required String password,
    required String confirmPassword,
    required bool setujuiKebijakan,
  });

  /// Verify OTP untuk aktivasi akun
  /// Returns AuthTokenModel dengan tokens (karena langsung login)
  Future<AuthTokenModel> verifyOtp({
    required String email,
    required String otpCode,
  });

  /// Request kirim ulang OTP
  /// Returns ResendOtpResponseModel dengan message dan expiresIn
  Future<ResendOtpResponseModel> resendOtp({required String email});

  /// Logout - invalidate tokens di server
  /// Returns void (response body tidak perlu diproses)
  /// 200 OK atau 401 (token_revoked) keduanya dianggap success
  Future<void> logout();
}

/// Implementasi AuthRemoteDataSource menggunakan Dio
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _authenticatedDio;
  final Dio _unauthenticatedDio;

  AuthRemoteDataSourceImpl({Dio? authenticatedDio, Dio? unauthenticatedDio})
    : _authenticatedDio = authenticatedDio ?? AuthenticatedClient.instance,
      _unauthenticatedDio =
          unauthenticatedDio ?? UnauthenticatedClient.instance;

  @override
  Future<AuthTokenModel> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/api/v1/auth/mobile/login',
        data: {'identifier': identifier, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final tokens = AuthTokenModel.fromJson(data);

      return tokens;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _authenticatedDio.get('/auth/me');
      final data = response.data as Map<String, dynamic>;
      final userData = data['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<(AuthTokenModel?, GoogleOAuthResponseModel?)> loginWithGoogle({
    required String googleToken,
  }) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/api/v1/auth/mobile/oauth',
        data: {'google_token': googleToken},
      );

      final data = response.data as Map<String, dynamic>;
      final statusCode = response.statusCode;

      // Status 200: User sudah pernah login, return tokens
      if (statusCode == 200) {
        final tokens = AuthTokenModel.fromJson(data);
        return (tokens, null);
      }

      // Status 202: User baru perlu registrasi, return temp user data
      if (statusCode == 202) {
        final oauthResponse = GoogleOAuthResponseModel.fromJson(data);
        return (null, oauthResponse);
      }

      // Handle unexpected status code
      throw ServerException(
        'Response tidak valid dari server.',
        statusCode: statusCode,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<AuthTokenModel> completeGoogleOAuth({
    required String tempUserId,
    required String noWhatsapp,
    required String namaLengkap,
  }) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/api/v1/auth/mobile/oauth/complete',
        data: {
          'temp_user_id': tempUserId,
          'no_whatsapp': noWhatsapp,
          'nama_lengkap': namaLengkap,
        },
      );

      final data = response.data as Map<String, dynamic>;
      return AuthTokenModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<RegisterResponseModel> register({
    required String namaLengkap,
    required String email,
    required String noWhatsapp,
    required String password,
    required String confirmPassword,
    required bool setujuiKebijakan,
  }) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/api/v1/auth/mobile/register',
        data: {
          'nama_lengkap': namaLengkap,
          'email': email,
          'no_whatsapp': noWhatsapp,
          'password': password,
          'confirm_password': confirmPassword,
          'setuju_kebijakan': setujuiKebijakan,
        },
      );

      final data = response.data as Map<String, dynamic>;
      return RegisterResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<AuthTokenModel> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/api/v1/auth/mobile/verify-otp',
        data: {'email': email, 'otp_code': otpCode},
      );

      final data = response.data as Map<String, dynamic>;
      return AuthTokenModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<ResendOtpResponseModel> resendOtp({required String email}) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/api/v1/auth/mobile/resend-otp',
        data: {'email': email},
      );

      final data = response.data as Map<String, dynamic>;
      return ResendOtpResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      // POST tanpa body ke /api/v1/auth/logout
      // AuthenticatedClient akan mengirim request dengan access token
      await _authenticatedDio.post(
        '/api/v1/auth/logout',
        options: Options(
          connectTimeout: const Duration(seconds: 1),
          receiveTimeout: const Duration(seconds: 1),
        ),
      );

      // 200 OK - logout berhasil
    } on DioException catch (e) {
      // Handle 401 (token_revoked) - token sudah invalid, dianggap success
      if (e.response?.statusCode == 401) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic> &&
            responseData['error'] == 'token_revoked') {
          // Token sudah di-revoke, logout tetap dianggap success
          return;
        }
      }
      // Error lain tetap throw untuk ditangani di repository
      throw _handleDioException(e);
    } catch (e) {
      throw ServerException(
        'Terjadi kesalahan yang tidak expected. Silakan coba lagi.',
      );
    }
  }

  ServerException _handleDioException(DioException e) {
    final statusCode = e.response?.statusCode;

    // Parse error message dari response jika ada
    String errorMessage;
    if (e.response?.data is Map<String, dynamic>) {
      final responseData = e.response!.data as Map<String, dynamic>;
      errorMessage =
          responseData['message'] as String? ?? _getDefaultMessage(statusCode);
    } else {
      errorMessage = _getDefaultMessage(statusCode);
    }

    return ServerException(errorMessage, statusCode: statusCode);
  }

  String _getDefaultMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Request tidak valid. Periksa data yang dikirim.';
      case 401:
        return 'Autentikasi tidak valid.';
      case 403:
        return 'Anda tidak memiliki akses ke fitur ini.';
      case 429:
        return 'Terlalu banyak percobaan login. Silakan coba beberapa saat lagi.';
      case 500:
        return 'Terjadi kesalahan server.';
      default:
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
  }
}
