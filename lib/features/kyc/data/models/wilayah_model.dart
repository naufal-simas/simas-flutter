import 'package:simas_mobile/features/kyc/business/entities/wilayah_entity.dart';

/// Model untuk data wilayah (provinsi, kota, kecamatan, kelurahan).
/// Extends WilayahEntity dan menambahkan JSON serialization.
class WilayahModel extends WilayahEntity {
  const WilayahModel({
    required super.code,
    required super.name,
  });

  /// Parse dari API response {"code": "...", "name": "..."}
  factory WilayahModel.fromJson(Map<String, dynamic> json) {
    return WilayahModel(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
    };
  }

  /// Convert dari Entity ke Model
  factory WilayahModel.fromEntity(WilayahEntity entity) {
    return WilayahModel(code: entity.code, name: entity.name);
  }
}
