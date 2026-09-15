import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_session_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_token_entity.dart';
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
/// │ Get Current User                  │ NON-BLOCKING                 │
/// │                                   │ - Gagal cache = ignore      │
/// │                                   │ - User sudah logged in       │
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
      // 1. PRIMARY: Get from remote
      final (user, tokens) = await remoteDataSource.login(
        username: params.identifier,
        password: params.password,
      );

      // 2. MANDATORY CACHE: Simpan ke local storage
      // Jika gagal cache, LOGIN GAGAL (tidak bisa offline mode)
      // Ini penting agar user bisa akses offline setelah login
      await Future.wait([
        localDataSource.saveTokens(tokens),
        localDataSource.saveUser(user),
      ]);

      return Right(AuthSessionEntity(user: user, tokens: tokens));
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

      // 2. NON-BLOCKING CACHE: Update local cache
      // Jika gagal cache, ignore (user sudah logged in dari login)
      // Ini hanya untuk sync data terbaru, bukan untuk auth validity
      _tryCache(() => localDataSource.saveUser(user));

      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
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

  /// Try to cache data, ignore failures
  /// Used for NON-CRITICAL operations (like sync user data)
  Future<void> _tryCache(Future<void> Function() cacheOperation) async {
    try {
      await cacheOperation();
    } catch (_) {
      // Ignore - user sudah logged in dari login
      // Ini hanya untuk sync data terbaru
    }
  }
}
