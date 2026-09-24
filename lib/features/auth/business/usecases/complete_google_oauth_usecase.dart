import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/auth_session_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Use case untuk complete Google OAuth registration
class CompleteGoogleOAuthUsecase {
  final AuthRepository repository;

  CompleteGoogleOAuthUsecase(this.repository);

  /// Execute complete Google OAuth registration
  /// Returns Either dengan Failure atau AuthSessionEntity
  Future<Either<Failure, AuthSessionEntity>> call(CompleteGoogleOAuthParams params) {
    return repository.completeGoogleOAuth(
      tempUserId: params.tempUserId,
      noWhatsapp: params.noWhatsapp,
      namaLengkap: params.namaLengkap,
    );
  }
}

/// Parameters untuk complete Google OAuth
class CompleteGoogleOAuthParams extends Equatable {
  final String tempUserId;
  final String noWhatsapp;
  final String namaLengkap;

  const CompleteGoogleOAuthParams({
    required this.tempUserId,
    required this.noWhatsapp,
    required this.namaLengkap,
  });

  @override
  List<Object?> get props => [tempUserId, noWhatsapp, namaLengkap];
}
