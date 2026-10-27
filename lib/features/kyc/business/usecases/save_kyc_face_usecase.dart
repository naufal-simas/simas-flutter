import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/kyc_face_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk menyimpan path gambar wajah KYC.
class SaveKycFaceUsecase {
  final KycRepository repository;

  SaveKycFaceUsecase(this.repository);

  Future<Either<Failure, KycFaceEntity>> call(String imagePath) {
    return repository.saveKycFace(imagePath);
  }
}
