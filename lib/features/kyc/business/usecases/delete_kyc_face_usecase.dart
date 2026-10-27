import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk menghapus gambar wajah KYC (file & storage).
class DeleteKycFaceUsecase {
  final KycRepository repository;

  DeleteKycFaceUsecase(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.deleteKycFace();
  }
}
