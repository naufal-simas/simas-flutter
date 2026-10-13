import 'package:equatable/equatable.dart';

/// Entity untuk data form KYC KTP.
/// Disimpan ke SecureStorage setelah user mengisi dan submit form.
/// Semua field WAJIB terisi (required).
class KtpFormEntity extends Equatable {
  // Data pribadi
  final String nik;
  final String nama;
  final String tempatLahir;
  final DateTime tanggalLahir;
  final String jenisKelamin;
  final String agama;
  final String statusPerkawinan;
  final String pekerjaan;
  final String kewarganegaraan;

  // Alamat
  final String alamat;
  final String rt;
  final String rw;
  final String kodePos;

  // Wilayah (dengan code untuk API)
  final String provinsiCode;
  final String provinsiName;
  final String kotaCode;
  final String kotaName;
  final String kecamatanCode;
  final String kecamatanName;
  final String kelurahanCode;
  final String kelurahanName;

  const KtpFormEntity({
    required this.nik,
    required this.nama,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.agama,
    required this.statusPerkawinan,
    required this.pekerjaan,
    required this.kewarganegaraan,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.kodePos,
    required this.provinsiCode,
    required this.provinsiName,
    required this.kotaCode,
    required this.kotaName,
    required this.kecamatanCode,
    required this.kecamatanName,
    required this.kelurahanCode,
    required this.kelurahanName,
  });

  @override
  List<Object?> get props => [
        nik,
        nama,
        tempatLahir,
        tanggalLahir,
        jenisKelamin,
        agama,
        statusPerkawinan,
        pekerjaan,
        kewarganegaraan,
        alamat,
        rt,
        rw,
        kodePos,
        provinsiCode,
        provinsiName,
        kotaCode,
        kotaName,
        kecamatanCode,
        kecamatanName,
        kelurahanCode,
        kelurahanName,
      ];
}
