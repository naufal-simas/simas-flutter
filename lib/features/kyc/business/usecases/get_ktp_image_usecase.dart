import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk mengambil data gambar KTP dari storage.
class GetKtpImageUsecase {
  final KycRepository repository;

  GetKtpImageUsecase(this.repository);

  Future<Either<Failure, KtpImageEntity?>> call() {
    return repository.getKtpImage();
  }
}
