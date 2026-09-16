import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';

/// Usecase untuk mengambil data user saat ini dari API
class GetCurrentUserUsecase {
  final AuthRepository repository;

  GetCurrentUserUsecase(this.repository);

  /// Ambil data user dari API
  /// Returns Either dengan Failure atau UserEntity
  Future<Either<Failure, UserEntity>> call() async {
    return repository.getCurrentUser();
  }
}
