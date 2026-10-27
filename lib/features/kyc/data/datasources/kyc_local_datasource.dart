import 'dart:io';

import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';
import 'package:simas_mobile/features/kyc/data/models/ktp_form_model.dart';
import 'package:simas_mobile/features/kyc/data/models/ktp_image_model.dart';
import 'package:simas_mobile/features/kyc/data/models/kyc_face_model.dart';

/// Data source untuk KYC dari local storage.
abstract class KycLocalDataSource {
  // KtpImage operations
  Future<KtpImageModel?> getKtpImage();
  Future<void> saveKtpImage(KtpImageModel image);
  Future<void> deleteKtpImageFile(String path);
  Future<void> clearKtpImage();

  // KtpForm operations
  Future<KtpFormModel?> getKycFormData();
  Future<void> saveKycFormData(KtpFormModel formData);
  Future<void> clearKycFormData();

  // KycFace operations
  Future<KycFaceModel?> getKycFace();
  Future<void> saveKycFace(KycFaceModel face);
  Future<void> deleteKycFaceFile(String path);
  Future<void> clearKycFace();
}

/// Implementasi KycLocalDataSource menggunakan SecureStorage
class KycLocalDataSourceImpl implements KycLocalDataSource {
  // ─── KtpImage operations ───────────────────────────────────────

  @override
  Future<KtpImageModel?> getKtpImage() async {
    try {
      final data = await SecureStorage.getMap(SecureStorageKeys.ktpImage);
      if (data == null) return null;
      return KtpImageModel.fromJson(data);
    } catch (e) {
      throw CacheException('Gagal mengambil data gambar KTP: $e');
    }
  }

  @override
  Future<void> saveKtpImage(KtpImageModel image) async {
    try {
      await SecureStorage.setMap(SecureStorageKeys.ktpImage, image.toJson());
    } catch (e) {
      throw CacheException('Gagal menyimpan data gambar KTP: $e');
    }
  }

  @override
  Future<void> deleteKtpImageFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw CacheException('Gagal menghapus file gambar KTP: $e');
    }
  }

  @override
  Future<void> clearKtpImage() async {
    try {
      await SecureStorage.remove(SecureStorageKeys.ktpImage);
    } catch (e) {
      throw CacheException('Gagal menghapus data gambar KTP: $e');
    }
  }

  // ─── KtpForm operations ───────────────────────────────────────

  @override
  Future<KtpFormModel?> getKycFormData() async {
    try {
      final data = await SecureStorage.getMap(SecureStorageKeys.kycFormData);
      if (data == null) return null;
      return KtpFormModel.fromJson(data);
    } catch (e) {
      throw CacheException('Gagal mengambil data form KYC: $e');
    }
  }

  @override
  Future<void> saveKycFormData(KtpFormModel formData) async {
    try {
      await SecureStorage.setMap(SecureStorageKeys.kycFormData, formData.toJson());
    } catch (e) {
      throw CacheException('Gagal menyimpan data form KYC: $e');
    }
  }

  @override
  Future<void> clearKycFormData() async {
    try {
      await SecureStorage.remove(SecureStorageKeys.kycFormData);
    } catch (e) {
      throw CacheException('Gagal menghapus data form KYC: $e');
    }
  }

  // ─── KycFace operations ─────────────────────────────────────

  @override
  Future<KycFaceModel?> getKycFace() async {
    try {
      final data = await SecureStorage.getMap(SecureStorageKeys.kycFace);
      if (data == null) return null;
      return KycFaceModel.fromJson(data);
    } catch (e) {
      throw CacheException('Gagal mengambil data gambar wajah KYC: $e');
    }
  }

  @override
  Future<void> saveKycFace(KycFaceModel face) async {
    try {
      await SecureStorage.setMap(SecureStorageKeys.kycFace, face.toJson());
    } catch (e) {
      throw CacheException('Gagal menyimpan data gambar wajah KYC: $e');
    }
  }

  @override
  Future<void> deleteKycFaceFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw CacheException('Gagal menghapus file gambar wajah KYC: $e');
    }
  }

  @override
  Future<void> clearKycFace() async {
    try {
      await SecureStorage.remove(SecureStorageKeys.kycFace);
    } catch (e) {
      throw CacheException('Gagal menghapus data gambar wajah KYC: $e');
    }
  }
}
