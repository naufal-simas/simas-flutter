import 'package:equatable/equatable.dart';

/// Entity untuk response OAuth dari server saat butuh registrasi
/// Response dari endpoint /api/v1/auth/mobile/oauth (status 202)
///
/// NOTE: Response ini TIDAK disimpan ke storage
class GoogleOAuthResponseEntity extends Equatable {
  /// Status registrasi: "require_whatsapp"
  final String accountState;

  /// Temporary user ID untuk registrasi
  final String tempUserId;

  /// Waktu expires dalam detik
  final int expiresIn;

  const GoogleOAuthResponseEntity({
    required this.accountState,
    required this.tempUserId,
    required this.expiresIn,
  });

  /// Check apakah butuh verifikasi WhatsApp
  bool get requiresWhatsapp => accountState == 'require_whatsapp';

  @override
  List<Object?> get props => [accountState, tempUserId, expiresIn];
}
