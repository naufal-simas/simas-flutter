import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';

/// Usecase untuk scan data KTP menggunakan OCR.
/// Returns raw `Map<String, dynamic>` untuk langsung populate ke form.
class ScanKtpUsecase {
  final KycRepository repository;

  ScanKtpUsecase(this.repository);

  /// Scan KTP dari path gambar.
  /// Returns Either dengan:
  /// - Right(Map): Data OCR berhasil diekstrak
  /// - Left(Failure): Gagal scan
  Future<Either<Failure, Map<String, dynamic>>> call(String imagePath) {
    return repository.scanKtpData(imagePath);
  }
}
