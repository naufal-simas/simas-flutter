import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/wilayah_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk mengambil daftar provinsi.
class GetProvincesUsecase {
  final KycRepository repository;

  GetProvincesUsecase(this.repository);

  Future<Either<Failure, List<WilayahEntity>>> call() {
    return repository.getProvinces();
  }
}

/// Usecase untuk mengambil daftar kabupaten/kota.
class GetRegenciesUsecase {
  final KycRepository repository;

  GetRegenciesUsecase(this.repository);

  Future<Either<Failure, List<WilayahEntity>>> call(String provinceCode) {
    return repository.getRegencies(provinceCode);
  }
}

/// Usecase untuk mengambil daftar kecamatan.
class GetDistrictsUsecase {
  final KycRepository repository;

  GetDistrictsUsecase(this.repository);

  Future<Either<Failure, List<WilayahEntity>>> call(String regencyCode) {
    return repository.getDistricts(regencyCode);
  }
}

/// Usecase untuk mengambil daftar kelurahan.
class GetVillagesUsecase {
  final KycRepository repository;

  GetVillagesUsecase(this.repository);

  Future<Either<Failure, List<WilayahEntity>>> call(String districtCode) {
    return repository.getVillages(districtCode);
  }
}
