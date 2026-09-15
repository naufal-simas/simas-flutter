import 'dart:async';
import 'package:dio/dio.dart';
import 'package:simas_mobile/core/network/api_client.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';
import 'package:simas_mobile/features/auth/data/models/auth_token_model.dart';

typedef _RequestCompleter = ({
  RequestOptions requestOptions,
  Completer<Response> completer
});

/// Callback type for when authentication fails (refresh token expired/invalid)
typedef AuthFailureCallback = void Function();

/// Interceptor untuk auto-refresh accessToken saat expired.
/// Menggunakan QueuedInterceptor untuk menghindari race condition.
class TokenRefreshInterceptor extends QueuedInterceptor {
  final Dio _dio;
  bool _isRefreshing = false;
  final List<_RequestCompleter> _pendingRequests = [];

  TokenRefreshInterceptor(this._dio);

  /// Static callback yang dipanggil ketika refresh gagal.
  /// Harus diset oleh AuthSessionNotifier saat initialization.
  static AuthFailureCallback? onAuthFailure;

  /// Set callback untuk handle auth failure
  static void setAuthFailureCallback(AuthFailureCallback callback) {
    onAuthFailure = callback;
  }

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

    // Baca access token dari structured storage
    final tokensData = await SecureStorage.getMap(SecureStorageKeys.authTokens);
    if (tokensData != null) {
      final tokens = AuthTokenModel.fromJson(tokensData);
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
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
        final newTokens = await _refreshToken();

        // Simpan tokens sebagai structured object
        await SecureStorage.setMap(
          SecureStorageKeys.authTokens,
          AuthTokenModel(
            accessToken: newTokens.accessToken,
            refreshToken: newTokens.refreshToken,
          ).toJson(),
        );

        // Retry pending requests dengan token baru
        for (final pending in _pendingRequests) {
          pending.requestOptions.headers['Authorization'] = 'Bearer ${newTokens.accessToken}';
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

        // Hapus semua auth data (structured storage)
        await SecureStorage.remove(SecureStorageKeys.authTokens);
        await SecureStorage.remove(SecureStorageKeys.userData);

        // Panggil callback untuk notify app bahwa auth gagal
        _isRefreshing = false;
        onAuthFailure?.call();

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
  Future<AuthTokenModel> _refreshToken() async {
    // Baca refresh token dari structured storage
    final tokensData = await SecureStorage.getMap(SecureStorageKeys.authTokens);
    if (tokensData == null) {
      throw Exception('Auth tokens not found. User may not be logged in.');
    }

    final currentTokens = AuthTokenModel.fromJson(tokensData);

    // DummyJSON refresh endpoint
    final response = await _dio.post(
      '/auth/refresh',
      data: {'refreshToken': currentTokens.refreshToken},
      options: Options(
        extra: {skipAuthKey: true}, // skip auth interceptor
      ),
    );

    return AuthTokenModel(
      accessToken: response.data['accessToken'] as String,
      refreshToken: response.data['refreshToken'] as String,
    );
  }

  /// Retry request dengan options yang sama
  Future<Response<dynamic>> _retry(RequestOptions requestOptions) {
    return _dio.fetch(requestOptions);
  }
}
