import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';

/// Model untuk path gambar KTP hasil crop.
/// Extends KtpImageEntity dan menambahkan JSON serialization.
class KtpImageModel extends KtpImageEntity {
  const KtpImageModel({required super.imagePath});

  /// Parse dari SecureStorage JSON
  factory KtpImageModel.fromJson(Map<String, dynamic> json) {
    return KtpImageModel(imagePath: json['image_path'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'image_path': imagePath};
  }

  /// Convert dari Entity ke Model
  factory KtpImageModel.fromEntity(KtpImageEntity entity) {
    return KtpImageModel(imagePath: entity.imagePath);
  }
}
