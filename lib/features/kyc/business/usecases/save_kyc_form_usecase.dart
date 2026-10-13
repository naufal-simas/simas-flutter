import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk menyimpan data form KYC.
class SaveKycFormUsecase {
  final KycRepository repository;

  SaveKycFormUsecase(this.repository);

  Future<Either<Failure, void>> call(KtpFormEntity data) {
    return repository.saveKycFormData(data);
  }
}

/// Usecase untuk mengambil data form KYC dari storage.
class GetKycFormUsecase {
  final KycRepository repository;

  GetKycFormUsecase(this.repository);

  Future<Either<Failure, KtpFormEntity?>> call() {
    return repository.getKycFormData();
  }
}
