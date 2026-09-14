import 'package:dio/dio.dart';
import 'package:simas_mobile/app/config/app_config.dart';
import 'package:simas_mobile/core/network/token_refresh_interceptor.dart';

/// Key untuk menandai request yang tidak perlu accessToken
const String skipAuthKey = 'skipAuth';

/// Singleton Dio client dengan auto token refresh.
abstract final class ApiClient {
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

    // Add interceptors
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
