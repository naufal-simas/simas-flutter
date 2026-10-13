import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/kyc/business/entities/wilayah_entity.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_provider_dependencies.dart';

/// Provider untuk daftar provinsi.
/// Menggunakan FutureProvider untuk fetch data dari API.
final provincesProvider = FutureProvider<List<WilayahEntity>>((ref) async {
  final result = await ref.watch(getProvincesUsecaseProvider)();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});

/// Provider untuk daftar kabupaten/kota berdasarkan kode provinsi.
final regenciesProvider =
    FutureProvider.family<List<WilayahEntity>, String>((ref, provinceCode) async {
  final result = await ref.watch(getRegenciesUsecaseProvider)(provinceCode);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});

/// Provider untuk daftar kecamatan berdasarkan kode kabupaten/kota.
final districtsProvider =
    FutureProvider.family<List<WilayahEntity>, String>((ref, regencyCode) async {
  final result = await ref.watch(getDistrictsUsecaseProvider)(regencyCode);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});

/// Provider untuk daftar kelurahan berdasarkan kode kecamatan.
final villagesProvider =
    FutureProvider.family<List<WilayahEntity>, String>((ref, districtCode) async {
  final result = await ref.watch(getVillagesUsecaseProvider)(districtCode);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
