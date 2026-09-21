import 'package:simas_mobile/features/auth/business/entities/register_response_entity.dart';

/// Model untuk response registrasi dari API
class RegisterResponseModel extends RegisterResponseEntity {
  const RegisterResponseModel({
    required super.message,
    required super.email,
    required super.expiresIn,
  });

  /// Parse dari response API dengan snake_case keys
  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      message: json['message'] as String,
      email: json['email'] as String,
      expiresIn: json['expires_in'] as int,
    );
  }

  /// Convert ke JSON (untuk logging/debugging)
  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'email': email,
      'expires_in': expiresIn,
    };
  }
}
