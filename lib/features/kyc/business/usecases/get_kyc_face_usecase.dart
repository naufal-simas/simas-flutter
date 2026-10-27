import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/kyc_face_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk mengambil path gambar wajah KYC dari storage.
class GetKycFaceUsecase {
  final KycRepository repository;

  GetKycFaceUsecase(this.repository);

  Future<Either<Failure, KycFaceEntity?>> call() {
    return repository.getKycFace();
  }
}
