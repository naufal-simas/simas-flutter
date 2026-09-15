import 'package:dio/dio.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/network/api_client.dart';
import 'package:simas_mobile/features/auth/data/models/auth_token_model.dart';
import 'package:simas_mobile/features/auth/data/models/user_model.dart';

/// Data source untuk autentikasi dari remote API (DummyJSON)
abstract class AuthRemoteDataSource {
  /// Login dengan username dan password, returns (user, tokens)
  Future<(UserModel, AuthTokenModel)> login({
    required String username,
    required String password,
  });

  /// Get current authenticated user
  Future<UserModel> getCurrentUser();
}

/// Implementasi AuthRemoteDataSource menggunakan Dio
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _authenticatedDio;
  final Dio _unauthenticatedDio;

  AuthRemoteDataSourceImpl({
    Dio? authenticatedDio,
    Dio? unauthenticatedDio,
  })  : _authenticatedDio = authenticatedDio ?? AuthenticatedClient.instance,
        _unauthenticatedDio = unauthenticatedDio ?? UnauthenticatedClient.instance;

  @override
  Future<(UserModel, AuthTokenModel)> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _unauthenticatedDio.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 30,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data);
      final tokens = AuthTokenModel(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );

      return (user, tokens);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw const ServerException('Terjadi kesalahan yang tidak expected. Silakan coba lagi.');
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _authenticatedDio.get(
        '/auth/me',
      );

      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw const ServerException('Terjadi kesalahan yang tidak expected. Silakan coba lagi.');
    }
  }

  ServerException _handleDioException(DioException e) {
    final statusCode = e.response?.statusCode;

    // Parse error message dari response jika ada
    String errorMessage;
    if (e.response?.data is Map) {
      errorMessage = e.response?.data['message'] ??
                     e.response?.data['error'] ??
                     _getDefaultMessage(statusCode);
    } else {
      errorMessage = _getDefaultMessage(statusCode);
    }

    return ServerException(errorMessage, statusCode: statusCode);
  }

  String _getDefaultMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Username atau password tidak valid.';
      case 401:
        return 'Username atau password salah. Silakan coba lagi.';
      case 404:
        return 'Akun tidak ditemukan.';
      case 429:
        return 'Terlalu banyak percobaan login. Silakan coba beberapa saat lagi.';
      case 500:
      case 502:
        return 'Internal Server Error.';
      case 503:
        return 'Server sedang maintenance. Silakan coba beberapa saat lagi.';
      default:
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
  }
}
