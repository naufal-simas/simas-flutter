import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk menyimpan path gambar KTP.
class SaveKtpImageUsecase {
  final KycRepository repository;

  SaveKtpImageUsecase(this.repository);

  Future<Either<Failure, KtpImageEntity>> call(String tempImagePath) {
    return repository.saveKtpImage(tempImagePath);
  }
}
