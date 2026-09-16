import 'package:equatable/equatable.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_token_entity.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';

/// Entity untuk authentication session (user + tokens)
/// User bisa null jika login hanya mengembalikan tokens
class AuthSessionEntity extends Equatable {
  final UserEntity? user;
  final AuthTokenEntity tokens;

  const AuthSessionEntity({
    this.user,
    required this.tokens,
  });

  @override
  List<Object?> get props => [user, tokens];
}
