import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_session_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Use case untuk verifikasi OTP dan aktivasi akun
/// Jika berhasil, user langsung login (mendapat tokens)
class VerifyOtpUsecase {
  final AuthRepository repository;

  VerifyOtpUsecase(this.repository);

  /// Execute OTP verification dengan params
  /// Returns Either dengan Failure atau AuthSessionEntity (karena langsung login)
  Future<Either<Failure, AuthSessionEntity>> call(VerifyOtpParams params) {
    return repository.verifyOtp(
      email: params.email,
      otpCode: params.otpCode,
    );
  }
}

/// Parameters untuk OTP verification
class VerifyOtpParams extends Equatable {
  final String email;
  final String otpCode;

  const VerifyOtpParams({
    required this.email,
    required this.otpCode,
  });

  @override
  List<Object?> get props => [email, otpCode];
}
