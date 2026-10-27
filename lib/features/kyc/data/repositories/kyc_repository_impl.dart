import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/kyc_face_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/wilayah_entity.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';
import 'package:simas_mobile/features/kyc/data/datasources/kyc_local_datasource.dart';
import 'package:simas_mobile/features/kyc/data/datasources/kyc_remote_datasource.dart';
import 'package:simas_mobile/features/kyc/data/models/ktp_form_model.dart';
import 'package:simas_mobile/features/kyc/data/models/ktp_image_model.dart';
import 'package:simas_mobile/features/kyc/data/models/kyc_face_model.dart';

/// Implementasi KycRepository.
/// Menghandle operasi KYC: simpan gambar, scan OCR, dan data wilayah.
class KycRepositoryImpl implements KycRepository {
  final KycRemoteDataSource remoteDataSource;
  final KycLocalDataSource localDataSource;

  KycRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, KtpImageEntity>> saveKtpImage(
    String imagePath,
  ) async {
    try {
      // Simpan path ke storage (file sudah disimpan di scan_ktp_page.dart)
      final imageModel = KtpImageModel(imagePath: imagePath);
      await localDataSource.saveKtpImage(imageModel);

      return Right(imageModel);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal menyimpan gambar KTP: $e'));
    }
  }

  @override
  Future<Either<Failure, KtpImageEntity?>> getKtpImage() async {
    try {
      final image = await localDataSource.getKtpImage();
      return Right(image);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal mengambil data gambar KTP: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteKtpImage() async {
    try {
      // Ambil path dulu sebelum hapus
      final image = await localDataSource.getKtpImage();
      if (image != null) {
        await localDataSource.deleteKtpImageFile(image.imagePath);
      }
      await localDataSource.clearKtpImage();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal menghapus gambar KTP: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> scanKtpData(
    String imagePath,
  ) async {
    try {
      final data = await remoteDataSource.extractKtpData(imagePath);
      return Right(data);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Gagal memindai KTP: $e'));
    }
  }

  @override
  Future<Either<Failure, List<WilayahEntity>>> getProvinces() async {
    try {
      final provinces = await remoteDataSource.getProvinces();
      return Right(provinces);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Gagal mengambil data provinsi: $e'));
    }
  }

  @override
  Future<Either<Failure, List<WilayahEntity>>> getRegencies(
    String provinceCode,
  ) async {
    try {
      final regencies = await remoteDataSource.getRegencies(provinceCode);
      return Right(regencies);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Gagal mengambil datakabupaten/kota: $e'));
    }
  }

  @override
  Future<Either<Failure, List<WilayahEntity>>> getDistricts(
    String regencyCode,
  ) async {
    try {
      final districts = await remoteDataSource.getDistricts(regencyCode);
      return Right(districts);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Gagal mengambil data kecamatan: $e'));
    }
  }

  @override
  Future<Either<Failure, List<WilayahEntity>>> getVillages(
    String districtCode,
  ) async {
    try {
      final villages = await remoteDataSource.getVillages(districtCode);
      return Right(villages);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Gagal mengambil data kelurahan: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveKycFormData(KtpFormEntity data) async {
    try {
      final model = KtpFormModel.fromEntity(data);
      await localDataSource.saveKycFormData(model);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal menyimpan data form KYC: $e'));
    }
  }

  @override
  Future<Either<Failure, KtpFormEntity?>> getKycFormData() async {
    try {
      final formData = await localDataSource.getKycFormData();
      return Right(formData);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal mengambil data form KYC: $e'));
    }
  }

  @override
  Future<Either<Failure, KycFaceEntity>> saveKycFace(String imagePath) async {
    try {
      // Simpan path ke storage (file sudah disimpan di kyc_face_page.dart)
      final faceModel = KycFaceModel(imagePath: imagePath);
      await localDataSource.saveKycFace(faceModel);
      return Right(faceModel);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal menyimpan gambar wajah KYC: $e'));
    }
  }

  @override
  Future<Either<Failure, KycFaceEntity?>> getKycFace() async {
    try {
      final face = await localDataSource.getKycFace();
      return Right(face);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal mengambil gambar wajah KYC: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteKycFace() async {
    try {
      // Ambil path dulu sebelum hapus
      final face = await localDataSource.getKycFace();
      if (face != null) {
        await localDataSource.deleteKycFaceFile(face.imagePath);
      }
      await localDataSource.clearKycFace();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal menghapus gambar wajah KYC: $e'));
    }
  }
}
