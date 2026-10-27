import 'package:simas_mobile/features/kyc/business/entities/kyc_face_entity.dart';

/// Model untuk path gambar wajah KYC hasil liveness capture.
/// Extends KycFaceEntity dan menambahkan JSON serialization.
class KycFaceModel extends KycFaceEntity {
  const KycFaceModel({required super.imagePath});

  /// Parse dari SecureStorage JSON
  factory KycFaceModel.fromJson(Map<String, dynamic> json) {
    return KycFaceModel(imagePath: json['image_path'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'image_path': imagePath};
  }

  /// Convert dari Entity ke Model
  factory KycFaceModel.fromEntity(KycFaceEntity entity) {
    return KycFaceModel(imagePath: entity.imagePath);
  }
}
