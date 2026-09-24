import 'package:simas_mobile/features/auth/business/entities/google_oauth_response_entity.dart';

/// Model untuk response OAuth dari server saat butuh registrasi
/// Response dari endpoint /api/v1/auth/mobile/oauth (status 202)
class GoogleOAuthResponseModel extends GoogleOAuthResponseEntity {
  const GoogleOAuthResponseModel({
    required super.accountState,
    required super.tempUserId,
    required super.expiresIn,
  });

  /// Create model dari JSON response
  factory GoogleOAuthResponseModel.fromJson(Map<String, dynamic> json) {
    return GoogleOAuthResponseModel(
      accountState: json['account_state'] as String,
      tempUserId: json['temp_user_id'] as String,
      expiresIn: json['expires_in'] as int,
    );
  }

  /// Convert model ke JSON
  Map<String, dynamic> toJson() {
    return {
      'account_state': accountState,
      'temp_user_id': tempUserId,
      'expires_in': expiresIn,
    };
  }
}
