import 'package:equatable/equatable.dart';

/// Entity untuk response registrasi
/// Response dari endpoint /api/v1/auth/mobile/register
class RegisterResponseEntity extends Equatable {
  final String message;
  final String email;
  final int expiresIn;

  const RegisterResponseEntity({
    required this.message,
    required this.email,
    required this.expiresIn,
  });

  @override
  List<Object?> get props => [message, email, expiresIn];
}
