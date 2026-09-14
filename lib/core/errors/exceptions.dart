/// Base exception class
abstract class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Exception untuk server errors
class ServerException extends AppException {
  final int? statusCode;

  const ServerException(super.message, {this.statusCode});
}

/// Exception untuk cache/storage errors
class CacheException extends AppException {
  const CacheException(super.message);
}

/// Exception untuk network errors
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Exception untuk authentication errors
class AuthException extends AppException {
  const AuthException(super.message);
}
