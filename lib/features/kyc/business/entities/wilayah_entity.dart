import 'package:equatable/equatable.dart';

/// Entity untuk data wilayah (provinsi, kota, kecamatan, kelurahan).
/// Digunakan untuk dropdown dynamic di form KYC.
class WilayahEntity extends Equatable {
  final String code;
  final String name;

  const WilayahEntity({
    required this.code,
    required this.name,
  });

  @override
  List<Object?> get props => [code, name];
}
