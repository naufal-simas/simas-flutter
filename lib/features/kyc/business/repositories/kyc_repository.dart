import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/kyc_face_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/wilayah_entity.dart';

/// Repository interface untuk operasi KYC.
/// Mengikuti clean architecture pattern.
abstract class KycRepository {
  // ─── Image operations ─────────────────────────────────────────

  /// Simpan path gambar KTP ke local storage.
  Future<Either<Failure, KtpImageEntity>> saveKtpImage(String tempImagePath);

  /// Ambil data gambar KTP dari storage.
  Future<Either<Failure, KtpImageEntity?>> getKtpImage();

  /// Hapus file gambar KTP dan clear dari storage.
  Future<Either<Failure, void>> deleteKtpImage();

  // ─── OCR operations ───────────────────────────────────────────

  /// Scan data KTP dari gambar menggunakan OCR.
  /// Returns raw Map untuk langsung populate ke form (TIDAK disimpan ke storage).
  Future<Either<Failure, Map<String, dynamic>>> scanKtpData(String imagePath);

  // ─── Wilayah operations ──────────────────────────────────────

  /// Ambil daftar provinsi.
  Future<Either<Failure, List<WilayahEntity>>> getProvinces();

  /// Ambil daftar kabupaten/kota berdasarkan kode provinsi.
  Future<Either<Failure, List<WilayahEntity>>> getRegencies(String provinceCode);

  /// Ambil daftar kecamatan berdasarkan kode kabupaten/kota.
  Future<Either<Failure, List<WilayahEntity>>> getDistricts(String regencyCode);

  /// Ambil daftar kelurahan berdasarkan kode kecamatan.
  Future<Either<Failure, List<WilayahEntity>>> getVillages(String districtCode);

  // ─── Form operations ─────────────────────────────────────────

  /// Simpan data form KYC ke storage.
  Future<Either<Failure, void>> saveKycFormData(KtpFormEntity data);

  /// Ambil data form KYC dari storage.
  Future<Either<Failure, KtpFormEntity?>> getKycFormData();

  // ─── KYC Face operations ─────────────────────────────────────

  /// Ambil data gambar wajah KYC dari storage.
  Future<Either<Failure, KycFaceEntity?>> getKycFace();

  /// Simpan path gambar wajah KYC ke local storage.
  Future<Either<Failure, KycFaceEntity>> saveKycFace(String imagePath);

  /// Hapus file gambar wajah KYC dan clear dari storage.
  Future<Either<Failure, void>> deleteKycFace();
}
