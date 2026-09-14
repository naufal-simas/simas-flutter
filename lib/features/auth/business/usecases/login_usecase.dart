import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/respositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository repository;

  LoginUsecase(this.repository);

  Future<UserEntity> call(LoginParams params) {
    return repository.login(params: params);
  }
}

class LoginParams {
  const LoginParams({required this.identifier, required this.password});

  final String identifier;
  final String password;
}
