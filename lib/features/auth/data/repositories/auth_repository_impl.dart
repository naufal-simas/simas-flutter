import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_session_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_token_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/register_response_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/resend_otp_response_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';
import 'package:simas_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:simas_mobile/features/auth/data/datasources/auth_remote_datasource.dart';

/// Implementasi AuthRepository dengan Either pattern dan Clean Architecture
/// Repository DEPENDS ON datasources, NOT on storage directly
///
/// Caching Strategy:
/// ┌────────────────────────────────────────────────────────────────┐
/// │ AUTH OPERATION                    │ CACHE BEHAVIOR               │
/// ├───────────────────────────────────┼─────────────────────────────┤
/// │ Login                             │ MANDATORY (blocking)        │
/// │                                   │ - Gagal cache = gagal login │
/// │                                   │ - Pastikan offline mode work │
/// ├───────────────────────────────────┼─────────────────────────────┤
/// │ Get Current User                  │ MANDATORY (blocking)        │
/// │                                   │ - Gagal cache = gagal sync  │
/// │                                   │ - User perlu data valid     │
/// ├───────────────────────────────────┼─────────────────────────────┤
/// │ Get from Storage (Offline Mode)   │ MANDATORY (blocking)        │
/// │                                   │ - Gagal baca = gagal akses  │
/// └───────────────────────────────────┴─────────────────────────────┘
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, AuthSessionEntity>> login({
    required LoginParams params,
  }) async {
    try {
      // 1. PRIMARY: Get tokens from remote
      final tokens = await remoteDataSource.login(
        identifier: params.identifier,
        password: params.password,
      );

      // 2. MANDATORY CACHE: Simpan tokens ke local storage
      // Jika gagal cache, LOGIN GAGAL (tidak bisa offline mode)
      // Ini penting agar user bisa akses offline setelah login
      await localDataSource.saveTokens(tokens);

      // User belum ada dari login endpoint, return null
      return Right(AuthSessionEntity(tokens: tokens));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } on CacheException catch (_) {
      // Cache gagal = user tidak bisa offline mode = login gagal
      return const Left(CacheFailure(
        message: 'Login berhasil tapi gagal menyimpan data offline. '
            'Silakan coba lagi atau periksa penyimpanan perangkat.',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      // 1. PRIMARY: Get from remote
      final user = await remoteDataSource.getCurrentUser();

      // 2. MANDATORY CACHE: Update local cache
      // Jika gagal cache, SYNC GAGAL (data user tidak valid)
      // Ini penting agar data user selalu sinkron dan valid
      await localDataSource.saveUser(user);

      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } on CacheException catch (_) {
      return const Left(CacheFailure(
        message: 'Gagal menyimpan data user. Silakan coba lagi.',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getUserFromStorage() async {
    try {
      final user = await localDataSource.getUser();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Failed to get user from storage: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthTokenEntity?>> getTokensFromStorage() async {
    try {
      final tokens = await localDataSource.getTokens();
      return Right(tokens);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Failed to get tokens: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> hasValidToken() async {
    try {
      final hasToken = await localDataSource.hasValidToken();
      return Right(hasToken);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Failed to check token: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> clearAuth() async {
    try {
      await localDataSource.clearAuth();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Failed to clear auth: $e'));
    }
  }

  @override
  Future<Either<Failure, RegisterResponseEntity>> register({
    required String namaLengkap,
    required String email,
    required String noWhatsapp,
    required String password,
    required String confirmPassword,
    required bool setujuiKebijakan,
  }) async {
    try {
      // Call register API
      final response = await remoteDataSource.register(
        namaLengkap: namaLengkap,
        email: email,
        noWhatsapp: noWhatsapp,
        password: password,
        confirmPassword: confirmPassword,
        setujuiKebijakan: setujuiKebijakan,
      );

      // Email dan expiresIn akan dikirim via route parameter ke OTP page
      // Tidak perlu disimpan ke storage lagi

      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthSessionEntity>> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      // Call verify OTP API - returns AuthTokenModel directly
      final tokens = await remoteDataSource.verifyOtp(
        email: email,
        otpCode: otpCode,
      );

      // MANDATORY CACHE: Save tokens to storage
      // Jika gagal cache, VERIFY GAGAL (user tidak bisa login)
      await localDataSource.saveTokens(tokens);

      // Email tidak perlu di-clear dari storage karena tidak disimpan lagi

      return Right(AuthSessionEntity(tokens: tokens));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } on CacheException catch (_) {
      return const Left(CacheFailure(
        message: 'Verifikasi berhasil tapi gagal menyimpan data login. '
            'Silakan coba lagi.',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, ResendOtpResponseEntity>> resendOtp({
    required String email,
  }) async {
    try {
      final response = await remoteDataSource.resendOtp(email: email);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, GoogleOAuthResult>> loginWithGoogle({
    required String googleToken,
    required String googleName,
    required String googleEmail,
  }) async {
    try {
      // Call Google OAuth API
      final (tokens, oauthResponse) = await remoteDataSource.loginWithGoogle(
        googleToken: googleToken,
      );

      // Jika tokens ada, user sudah punya akun (status 200)
      if (tokens != null) {
        // MANDATORY CACHE: Simpan tokens ke storage
        await localDataSource.saveTokens(tokens);
        return Right(GoogleOAuthSuccess(tokens));
      }

      // Jika oauthResponse ada, user baru perlu registrasi (status 202)
      if (oauthResponse != null) {
        return Right(GoogleOAuthNeedsRegistration(
          response: oauthResponse,
          googleName: googleName,
          googleEmail: googleEmail,
        ));
      }

      // Unexpected state - seharusnya tidak terjadi
      return const Left(ServerFailure(
        message: 'Response tidak valid dari server.',
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } on CacheException catch (_) {
      return const Left(CacheFailure(
        message: 'Login berhasil tapi gagal menyimpan data offline. '
            'Silakan coba lagi atau periksa penyimpanan perangkat.',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthSessionEntity>> completeGoogleOAuth({
    required String tempUserId,
    required String noWhatsapp,
    required String namaLengkap,
  }) async {
    try {
      // Call complete Google OAuth API
      final tokens = await remoteDataSource.completeGoogleOAuth(
        tempUserId: tempUserId,
        noWhatsapp: noWhatsapp,
        namaLengkap: namaLengkap,
      );

      // MANDATORY CACHE: Simpan tokens ke storage
      await localDataSource.saveTokens(tokens);

      return Right(AuthSessionEntity(tokens: tokens));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } on CacheException catch (_) {
      return const Left(CacheFailure(
        message: 'Registrasi berhasil tapi gagal menyimpan data login. '
            'Silakan coba lagi.',
      ));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // 1. Call API untuk invalidate token di server
      // Ini akan membuat access token dan refresh token jadi invalid
      await remoteDataSource.logout();

      // 2. Clear local storage
      await localDataSource.clearAuth();

      return const Right(null);
    } on ServerException {
      // API error (bukan 401), tetap clear local storage
      // karena logout lokal tetap harus dilakukan
      try {
        await localDataSource.clearAuth();
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }

      return const Right(null);
    } on DioException {
      // Network error, tetap clear local storage
      try {
        await localDataSource.clearAuth();
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }

      return const Right(null);
    } on CacheException catch (e) {
      // Cache error tetap throw seperti clearAuth
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }
}
