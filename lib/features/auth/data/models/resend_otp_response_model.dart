import 'package:simas_mobile/features/auth/business/entities/resend_otp_response_entity.dart';

/// Model untuk response resend OTP dari API
class ResendOtpResponseModel extends ResendOtpResponseEntity {
  const ResendOtpResponseModel({
    required super.message,
    required super.expiresIn,
  });

  /// Parse dari response API dengan snake_case keys
  factory ResendOtpResponseModel.fromJson(Map<String, dynamic> json) {
    return ResendOtpResponseModel(
      message: json['message'] as String,
      expiresIn: json['expires_in'] as int,
    );
  }

  /// Convert ke JSON (untuk logging/debugging)
  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'expires_in': expiresIn,
    };
  }
}
