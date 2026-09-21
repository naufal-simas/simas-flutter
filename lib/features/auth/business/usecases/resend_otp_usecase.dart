import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/resend_otp_response_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Use case untuk request kirim ulang OTP
class ResendOtpUsecase {
  final AuthRepository repository;

  ResendOtpUsecase(this.repository);

  /// Execute resend OTP dengan params
  /// Returns Either dengan Failure atau ResendOtpResponseEntity
  Future<Either<Failure, ResendOtpResponseEntity>> call(ResendOtpParams params) {
    return repository.resendOtp(email: params.email);
  }
}

/// Parameters untuk resend OTP
class ResendOtpParams extends Equatable {
  final String email;

  const ResendOtpParams({required this.email});

  @override
  List<Object?> get props => [email];
}
