import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/register_response_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Use case untuk registrasi akun wali murid baru
class RegisterUsecase {
  final AuthRepository repository;

  RegisterUsecase(this.repository);

  /// Execute registration dengan params
  /// Returns Either dengan Failure atau RegisterResponseEntity
  Future<Either<Failure, RegisterResponseEntity>> call(RegisterParams params) {
    return repository.register(
      namaLengkap: params.namaLengkap,
      email: params.email,
      noWhatsapp: params.noWhatsapp,
      password: params.password,
      confirmPassword: params.confirmPassword,
      setujuiKebijakan: params.setujuiKebijakan,
    );
  }
}

/// Parameters untuk registration
class RegisterParams extends Equatable {
  final String namaLengkap;
  final String email;
  final String noWhatsapp;
  final String password;
  final String confirmPassword;
  final bool setujuiKebijakan;

  const RegisterParams({
    required this.namaLengkap,
    required this.email,
    required this.noWhatsapp,
    required this.password,
    required this.confirmPassword,
    required this.setujuiKebijakan,
  });

  @override
  List<Object?> get props => [
        namaLengkap,
        email,
        noWhatsapp,
        password,
        confirmPassword,
        setujuiKebijakan,
      ];
}
