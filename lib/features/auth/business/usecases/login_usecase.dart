import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_session_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Use case untuk login user
class LoginUsecase {
  final AuthRepository repository;

  LoginUsecase(this.repository);

  /// Execute login dengan params
  /// Returns Either dengan Failure atau AuthSessionEntity
  Future<Either<Failure, AuthSessionEntity>> call(LoginParams params) {
    return repository.login(params: params);
  }
}

/// Parameters untuk login
class LoginParams extends Equatable {
  final String identifier;
  final String password;

  const LoginParams({required this.identifier, required this.password});

  @override
  List<Object?> get props => [identifier, password];
}
