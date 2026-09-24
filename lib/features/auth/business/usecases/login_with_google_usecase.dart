import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Use case untuk login dengan Google OAuth
class LoginWithGoogleUsecase {
  final AuthRepository repository;

  LoginWithGoogleUsecase(this.repository);

  /// Execute login with Google
  /// Returns Either dengan Failure atau GoogleOAuthResult
  Future<Either<Failure, GoogleOAuthResult>> call(LoginWithGoogleParams params) {
    return repository.loginWithGoogle(
      googleToken: params.googleToken,
      googleName: params.googleName,
      googleEmail: params.googleEmail,
    );
  }
}

/// Parameters untuk login with Google
class LoginWithGoogleParams extends Equatable {
  final String googleToken;
  final String googleName;
  final String googleEmail;

  const LoginWithGoogleParams({
    required this.googleToken,
    required this.googleName,
    required this.googleEmail,
  });

  @override
  List<Object?> get props => [googleToken, googleName, googleEmail];
}
