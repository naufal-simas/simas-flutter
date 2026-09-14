import 'package:dio/dio.dart';

/// Base failure class untuk clean architecture
abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});
}

/// Failure untuk error dari API/Server
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

/// Failure untuk error dari cache/local storage
class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

/// Failure untuk error koneksi internet
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message});
}

/// Failure untuk error authentication/authorization
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.statusCode});
}

/// Failure untuk error validasi
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    required super.message,
    this.fieldErrors,
  });
}

/// Convert DioException ke Failure
Failure failureFromDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const NetworkFailure(message: 'Connection timeout');

    case DioExceptionType.connectionError:
      return const NetworkFailure(message: 'No internet connection');

    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final message = _extractErrorMessage(e.response);

      if (statusCode == 401) {
        return AuthFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == 422) {
        return ValidationFailure(message: message);
      }
      return ServerFailure(message: message, statusCode: statusCode);

    case DioExceptionType.cancel:
      return const ServerFailure(message: 'Request cancelled');

    default:
      return ServerFailure(message: e.message ?? 'Unknown error');
  }
}

String _extractErrorMessage(Response? response) {
  if (response == null) return 'Unknown error';

  // Coba extract dari response body
  if (response.data is Map) {
    final data = response.data as Map;
    return data['message'] ??
        data['error'] ??
        data['errors']?.toString() ??
        'Server error';
  }

  return 'Server error';
}
