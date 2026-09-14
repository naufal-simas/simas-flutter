import 'dart:async';
import 'package:dio/dio.dart';
import 'package:simas_mobile/core/network/api_client.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';

typedef _RequestCompleter = ({
  RequestOptions requestOptions,
  Completer<Response> completer
});

/// Interceptor untuk auto-refresh accessToken saat expired.
/// Menggunakan QueuedInterceptor untuk menghindari race condition.
class TokenRefreshInterceptor extends QueuedInterceptor {
  final Dio _dio;
  bool _isRefreshing = false;
  final List<_RequestCompleter> _pendingRequests = [];

  TokenRefreshInterceptor(this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth untuk request tertentu (misal: login, register)
    if (options.extra[skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    final accessToken = await SecureStorage.getString(SecureStorageKeys.accessToken);
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Skip auth request tidak perlu di-refresh
    if (err.requestOptions.extra[skipAuthKey] == true) {
      handler.next(err);
      return;
    }

    // Jika 401 dan sedang refresh, queue request untuk diretry nanti
    if (err.response?.statusCode == 401 && _isRefreshing) {
      _queueRequest(err.requestOptions, handler);
      return;
    }

    // Jika 401 tapi tidak sedang refresh, mulai proses refresh
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      try {
        final (newAccessToken, newRefreshToken) = await _refreshToken();

        await SecureStorage.setString(SecureStorageKeys.accessToken, newAccessToken);
        await SecureStorage.setString(SecureStorageKeys.refreshToken, newRefreshToken);

        // Retry pending requests dengan token baru
        for (final pending in _pendingRequests) {
          pending.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          pending.completer.complete(_retry(pending.requestOptions));
        }
        _pendingRequests.clear();

        // Retry request yang gagal
        _isRefreshing = false;
        handler.resolve(await _retry(err.requestOptions));
      } catch (e) {
        // Buat DioException yang konsisten untuk semua request yang gagal
        final refreshError = DioException(
          requestOptions: err.requestOptions,
          error: e.toString(),
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 401,
            requestOptions: err.requestOptions,
          ),
        );

        // Fail semua pending requests dengan error yang sama
        for (final pending in _pendingRequests) {
          pending.completer.completeError(refreshError);
        }
        _pendingRequests.clear();

        _isRefreshing = false;
        handler.reject(refreshError);
      }
      return;
    }

    // Error lain (bukan 401), pass through
    handler.next(err);
  }

  /// Queue request yang datang saat sedang refresh
  void _queueRequest(RequestOptions requestOptions, ErrorInterceptorHandler handler) {
    final completer = Completer<Response>();
    _pendingRequests.add((requestOptions: requestOptions, completer: completer));

    // Tunggu sampai completer resolved (saat refresh selesai)
    completer.future.then((response) {
      handler.resolve(response);
    }).catchError((error) {
      handler.reject(error as DioException);
    });
  }

  /// Refresh accessToken dan refreshToken
  Future<(String, String)> _refreshToken() async {
    final refreshToken = await SecureStorage.getString(
      SecureStorageKeys.refreshToken,
    );

    if (refreshToken == null) {
      throw Exception('Refresh token not found. User may not be logged in.');
    }

    // DummyJSON refresh endpoint
    final response = await _dio.post(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
      options: Options(
        extra: {skipAuthKey: true}, // skip auth interceptor
      ),
    );

    final newAccessToken = response.data['accessToken'] as String;
    final newRefreshToken = response.data['refreshToken'] as String;

    return (newAccessToken, newRefreshToken);
  }

  /// Retry request dengan options yang sama
  Future<Response<dynamic>> _retry(RequestOptions requestOptions) {
    return _dio.fetch(requestOptions);
  }
}
