import 'package:equatable/equatable.dart';

/// Entity untuk response resend OTP
/// Response dari endpoint /api/v1/auth/mobile/resend-otp
class ResendOtpResponseEntity extends Equatable {
  final String message;
  final int expiresIn;

  const ResendOtpResponseEntity({
    required this.message,
    required this.expiresIn,
  });

  @override
  List<Object?> get props => [message, expiresIn];
}
