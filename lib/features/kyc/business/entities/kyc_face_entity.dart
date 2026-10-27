import 'package:equatable/equatable.dart';

/// Entity untuk menyimpan path gambar wajah KYC hasil liveness capture.
/// Hanya path file gambar saja yang disimpan.
class KycFaceEntity extends Equatable {
  final String imagePath;

  const KycFaceEntity({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}
