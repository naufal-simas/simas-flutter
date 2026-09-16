import 'package:equatable/equatable.dart';

/// Entity untuk autentikasi tokens
class AuthTokenEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  const AuthTokenEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  /// Check if token is valid (not empty)
  bool get isValid => accessToken.isNotEmpty;

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresIn];
}
