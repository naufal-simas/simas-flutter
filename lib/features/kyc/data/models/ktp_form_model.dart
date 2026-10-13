import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';

/// Model untuk data form KYC KTP.
/// Extends KtpFormEntity dan menambahkan JSON serialization.
/// Semua field WAJIB terisi (required).
class KtpFormModel extends KtpFormEntity {
  const KtpFormModel({
    required super.nik,
    required super.nama,
    required super.tempatLahir,
    required super.tanggalLahir,
    required super.jenisKelamin,
    required super.agama,
    required super.statusPerkawinan,
    required super.pekerjaan,
    required super.kewarganegaraan,
    required super.alamat,
    required super.rt,
    required super.rw,
    required super.kodePos,
    required super.provinsiCode,
    required super.provinsiName,
    required super.kotaCode,
    required super.kotaName,
    required super.kecamatanCode,
    required super.kecamatanName,
    required super.kelurahanCode,
    required super.kelurahanName,
  });

  /// Parse dari SecureStorage JSON
  factory KtpFormModel.fromJson(Map<String, dynamic> json) {
    return KtpFormModel(
      nik: json['nik'] as String,
      nama: json['nama'] as String,
      tempatLahir: json['tempat_lahir'] as String,
      tanggalLahir: DateTime.parse(json['tanggal_lahir'] as String),
      jenisKelamin: json['jenis_kelamin'] as String,
      agama: json['agama'] as String,
      statusPerkawinan: json['status_perkawinan'] as String,
      pekerjaan: json['pekerjaan'] as String,
      kewarganegaraan: json['kewarganegaraan'] as String,
      alamat: json['alamat'] as String,
      rt: json['rt'] as String,
      rw: json['rw'] as String,
      kodePos: json['kode_pos'] as String,
      provinsiCode: json['provinsi_code'] as String,
      provinsiName: json['provinsi_name'] as String,
      kotaCode: json['kota_code'] as String,
      kotaName: json['kota_name'] as String,
      kecamatanCode: json['kecamatan_code'] as String,
      kecamatanName: json['kecamatan_name'] as String,
      kelurahanCode: json['kelurahan_code'] as String,
      kelurahanName: json['kelurahan_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nik': nik,
      'nama': nama,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': tanggalLahir.toIso8601String(),
      'jenis_kelamin': jenisKelamin,
      'agama': agama,
      'status_perkawinan': statusPerkawinan,
      'pekerjaan': pekerjaan,
      'kewarganegaraan': kewarganegaraan,
      'alamat': alamat,
      'rt': rt,
      'rw': rw,
      'kode_pos': kodePos,
      'provinsi_code': provinsiCode,
      'provinsi_name': provinsiName,
      'kota_code': kotaCode,
      'kota_name': kotaName,
      'kecamatan_code': kecamatanCode,
      'kecamatan_name': kecamatanName,
      'kelurahan_code': kelurahanCode,
      'kelurahan_name': kelurahanName,
    };
  }

  /// Convert dari Entity ke Model
  factory KtpFormModel.fromEntity(KtpFormEntity entity) {
    return KtpFormModel(
      nik: entity.nik,
      nama: entity.nama,
      tempatLahir: entity.tempatLahir,
      tanggalLahir: entity.tanggalLahir,
      jenisKelamin: entity.jenisKelamin,
      agama: entity.agama,
      statusPerkawinan: entity.statusPerkawinan,
      pekerjaan: entity.pekerjaan,
      kewarganegaraan: entity.kewarganegaraan,
      alamat: entity.alamat,
      rt: entity.rt,
      rw: entity.rw,
      kodePos: entity.kodePos,
      provinsiCode: entity.provinsiCode,
      provinsiName: entity.provinsiName,
      kotaCode: entity.kotaCode,
      kotaName: entity.kotaName,
      kecamatanCode: entity.kecamatanCode,
      kecamatanName: entity.kecamatanName,
      kelurahanCode: entity.kelurahanCode,
      kelurahanName: entity.kelurahanName,
    );
  }
}
