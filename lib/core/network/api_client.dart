import 'package:dio/dio.dart';
import 'package:simas_mobile/app/config/app_config.dart';
import 'package:simas_mobile/core/network/token_refresh_interceptor.dart';

/// Singleton Dio client untuk request yang memerlukan autentikasi.
/// Menggunakan auto token refresh via TokenRefreshInterceptor.
abstract final class AuthenticatedClient {
  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('[API] $obj'),
      ),
      TokenRefreshInterceptor(dio),
    ]);

    return dio;
  }
}

/// Singleton Dio client untuk request yang TIDAK memerlukan autentikasi.
/// Tidak menggunakan TokenRefreshInterceptor.
abstract final class UnauthenticatedClient {
  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('[API] $obj'),
      ),
    );

    return dio;
  }
}
