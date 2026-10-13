import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk menghapus gambar KTP.
class DeleteKtpImageUsecase {
  final KycRepository repository;

  DeleteKtpImageUsecase(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.deleteKtpImage();
  }
}
