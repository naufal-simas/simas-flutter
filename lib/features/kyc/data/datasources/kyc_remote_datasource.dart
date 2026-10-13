import 'dart:io';

import 'package:dio/dio.dart';
import 'package:simas_mobile/app/config/app_config.dart';
import 'package:simas_mobile/core/errors/exceptions.dart';
import 'package:simas_mobile/core/network/api_client.dart';
import 'package:simas_mobile/features/kyc/data/models/wilayah_model.dart';

/// Data source untuk KYC dari remote API.
abstract class KycRemoteDataSource {
  /// Ekstrak data KTP dari gambar menggunakan OCR API.
  /// Returns raw `Map<String, dynamic>` dari response API.
  Future<Map<String, dynamic>> extractKtpData(String imagePath);

  /// Get daftar provinsi
  Future<List<WilayahModel>> getProvinces();

  /// Get daftarkabupaten/kota berdasarkan kode provinsi
  Future<List<WilayahModel>> getRegencies(String provinceCode);

  /// Get daftar kecamatan berdasarkan kodekabupaten/kota
  Future<List<WilayahModel>> getDistricts(String regencyCode);

  /// Get daftar kelurahan berdasarkan kode kecamatan
  Future<List<WilayahModel>> getVillages(String districtCode);
}

/// Implementasi KycRemoteDataSource menggunakan Dio
class KycRemoteDataSourceImpl implements KycRemoteDataSource {
  static const String _ocrBaseUrl = AppConfig.ocrBaseUrl;
  static const String _wilayahBaseUrl = AppConfig.wilayahBaseUrl;

  Dio get _dio => UnauthenticatedClient.instance;

  @override
  Future<Map<String, dynamic>> extractKtpData(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        throw const ServerException('File gambar KTP tidak ditemukan');
      }

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imagePath,
          filename: 'ktp_image.jpg',
        ),
      });

      final response = await _dio.post(
        '$_ocrBaseUrl/api/extract-ktp',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        if (data['status'] == 'success') {
          return data['data'] as Map<String, dynamic>;
        } else {
          throw ServerException(
            data['message'] as String? ?? 'Gagal memindai KTP',
          );
        }
      } else {
        throw ServerException(
          'Response tidak valid dari server OCR',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Terjadi kesalahan saat memindai KTP: $e');
    }
  }

  @override
  Future<List<WilayahModel>> getProvinces() async {
    try {
      final response = await _dio.get(
        '$_wilayahBaseUrl/api/provinces.json',
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final list = data['data'] as List<dynamic>;
        return list
            .map((json) => WilayahModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          'Gagal mengambil data provinsi',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Terjadi kesalahan saat mengambil provinsi: $e');
    }
  }

  @override
  Future<List<WilayahModel>> getRegencies(String provinceCode) async {
    try {
      final response = await _dio.get(
        '$_wilayahBaseUrl/api/regencies/$provinceCode.json',
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final list = data['data'] as List<dynamic>;
        return list
            .map((json) => WilayahModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          'Gagal mengambil datakabupaten/kota',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Terjadi kesalahan saat mengambil kabupaten/kota: $e');
    }
  }

  @override
  Future<List<WilayahModel>> getDistricts(String regencyCode) async {
    try {
      final response = await _dio.get(
        '$_wilayahBaseUrl/api/districts/$regencyCode.json',
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final list = data['data'] as List<dynamic>;
        return list
            .map((json) => WilayahModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          'Gagal mengambil data kecamatan',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Terjadi kesalahan saat mengambil kecamatan: $e');
    }
  }

  @override
  Future<List<WilayahModel>> getVillages(String districtCode) async {
    try {
      final response = await _dio.get(
        '$_wilayahBaseUrl/api/villages/$districtCode.json',
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final list = data['data'] as List<dynamic>;
        return list
            .map((json) => WilayahModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          'Gagal mengambil data kelurahan',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Terjadi kesalahan saat mengambil kelurahan: $e');
    }
  }

  ServerException _handleDioException(DioException e) {
    final statusCode = e.response?.statusCode;

    String errorMessage;
    if (e.response?.data is Map<String, dynamic>) {
      final responseData = e.response!.data as Map<String, dynamic>;
      errorMessage = responseData['message'] as String? ??
          responseData['error'] as String? ??
          _getDefaultMessage(statusCode);
    } else {
      errorMessage = _getDefaultMessage(statusCode);
    }

    return ServerException(errorMessage, statusCode: statusCode);
  }

  String _getDefaultMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Request tidak valid';
      case 404:
        return 'Data tidak ditemukan';
      case 500:
        return 'Terjadi kesalahan server';
      default:
        return 'Tidak dapat terhubung ke server';
    }
  }
}
