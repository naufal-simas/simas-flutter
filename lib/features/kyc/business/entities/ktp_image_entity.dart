import 'package:equatable/equatable.dart';

/// Entity untuk menyimpan path gambar KTP hasil crop.
/// Data OCR TIDAK disimpan di sini - hanya path file gambar saja.
class KtpImageEntity extends Equatable {
  final String imagePath;

  const KtpImageEntity({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}
