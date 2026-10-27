import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/kyc/business/repositories/kyc_repository.dart';
import 'package:simas_mobile/features/kyc/business/usecases/delete_kyc_face_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/delete_ktp_image_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/get_kyc_face_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/get_ktp_image_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/get_wilayah_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/save_kyc_face_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/save_kyc_form_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/save_ktp_image_usecase.dart';
import 'package:simas_mobile/features/kyc/business/usecases/scan_ktp_usecase.dart';
import 'package:simas_mobile/features/kyc/data/datasources/kyc_local_datasource.dart';
import 'package:simas_mobile/features/kyc/data/datasources/kyc_remote_datasource.dart';
import 'package:simas_mobile/features/kyc/data/repositories/kyc_repository_impl.dart';

// ─── DataSource Providers ──────────────────────────────────────

/// Remote DataSource provider
final kycRemoteDataSourceProvider = Provider<KycRemoteDataSource>((ref) {
  return KycRemoteDataSourceImpl();
});

/// Local DataSource provider
final kycLocalDataSourceProvider = Provider<KycLocalDataSource>((ref) {
  return KycLocalDataSourceImpl();
});

// ─── Repository Provider ──────────────────────────────────────

/// Repository provider
final kycRepositoryProvider = Provider<KycRepository>((ref) {
  return KycRepositoryImpl(
    remoteDataSource: ref.watch(kycRemoteDataSourceProvider),
    localDataSource: ref.watch(kycLocalDataSourceProvider),
  );
});

// ─── Usecase Providers ─────────────────────────────────────────

/// Save KTP Image usecase provider
final saveKtpImageUsecaseProvider = Provider<SaveKtpImageUsecase>((ref) {
  return SaveKtpImageUsecase(ref.watch(kycRepositoryProvider));
});

/// Get KTP Image usecase provider
final getKtpImageUsecaseProvider = Provider<GetKtpImageUsecase>((ref) {
  return GetKtpImageUsecase(ref.watch(kycRepositoryProvider));
});

/// Delete KTP Image usecase provider
final deleteKtpImageUsecaseProvider = Provider<DeleteKtpImageUsecase>((ref) {
  return DeleteKtpImageUsecase(ref.watch(kycRepositoryProvider));
});

/// Scan KTP usecase provider
final scanKtpUsecaseProvider = Provider<ScanKtpUsecase>((ref) {
  return ScanKtpUsecase(ref.watch(kycRepositoryProvider));
});

/// Get Provinces usecase provider
final getProvincesUsecaseProvider = Provider<GetProvincesUsecase>((ref) {
  return GetProvincesUsecase(ref.watch(kycRepositoryProvider));
});

/// Get Regencies usecase provider
final getRegenciesUsecaseProvider = Provider<GetRegenciesUsecase>((ref) {
  return GetRegenciesUsecase(ref.watch(kycRepositoryProvider));
});

/// Get Districts usecase provider
final getDistrictsUsecaseProvider = Provider<GetDistrictsUsecase>((ref) {
  return GetDistrictsUsecase(ref.watch(kycRepositoryProvider));
});

/// Get Villages usecase provider
final getVillagesUsecaseProvider = Provider<GetVillagesUsecase>((ref) {
  return GetVillagesUsecase(ref.watch(kycRepositoryProvider));
});

/// Save KYC Form usecase provider
final saveKycFormUsecaseProvider = Provider<SaveKycFormUsecase>((ref) {
  return SaveKycFormUsecase(ref.watch(kycRepositoryProvider));
});

/// Get KYC Form usecase provider
final getKycFormUsecaseProvider = Provider<GetKycFormUsecase>((ref) {
  return GetKycFormUsecase(ref.watch(kycRepositoryProvider));
});

/// Save KYC Face usecase provider
final saveKycFaceUsecaseProvider = Provider<SaveKycFaceUsecase>((ref) {
  return SaveKycFaceUsecase(ref.watch(kycRepositoryProvider));
});

/// Get KYC Face usecase provider
final getKycFaceUsecaseProvider = Provider<GetKycFaceUsecase>((ref) {
  return GetKycFaceUsecase(ref.watch(kycRepositoryProvider));
});

/// Delete KYC Face usecase provider
final deleteKycFaceUsecaseProvider = Provider<DeleteKycFaceUsecase>((ref) {
  return DeleteKycFaceUsecase(ref.watch(kycRepositoryProvider));
});
