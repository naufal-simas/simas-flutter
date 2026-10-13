import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_provider_dependencies.dart';

/// State untuk KYC session.
class KycSessionState extends Equatable {
  final KtpImageEntity? ktpImage;
  final KtpFormEntity? kycFormData;
  final bool isLoadingSaveImage;
  final bool isLoadingScan;
  final bool isLoadingSaveForm;
  final String? error;

  const KycSessionState({
    this.ktpImage,
    this.kycFormData,
    this.isLoadingSaveImage = false,
    this.isLoadingScan = false,
    this.isLoadingSaveForm = false,
    this.error,
  });

  KycSessionState copyWith({
    KtpImageEntity? ktpImage,
    KtpFormEntity? kycFormData,
    bool? isLoadingSaveImage,
    bool? isLoadingScan,
    bool? isLoadingSaveForm,
    String? error,
  }) {
    return KycSessionState(
      ktpImage: ktpImage ?? this.ktpImage,
      kycFormData: kycFormData ?? this.kycFormData,
      isLoadingSaveImage: isLoadingSaveImage ?? this.isLoadingSaveImage,
      isLoadingScan: isLoadingScan ?? this.isLoadingScan,
      isLoadingSaveForm: isLoadingSaveForm ?? this.isLoadingSaveForm,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        ktpImage,
        kycFormData,
        isLoadingSaveImage,
        isLoadingScan,
        isLoadingSaveForm,
        error,
      ];
}

/// Notifier untuk KYC session state.
class KycSessionNotifier extends Notifier<KycSessionState> {
  @override
  KycSessionState build() {
    return const KycSessionState();
  }

  /// Simpan gambar KTP (copy ke AppSupportDir, save path ke storage).
  Future<bool> saveKtpImage(String tempImagePath) async {
    state = state.copyWith(isLoadingSaveImage: true, error: null);

    final result = await ref.read(saveKtpImageUsecaseProvider)(tempImagePath);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoadingSaveImage: false,
          error: failure.message,
        );
        return false;
      },
      (image) {
        state = state.copyWith(
          isLoadingSaveImage: false,
          ktpImage: image,
        );
        return true;
      },
    );
  }

  /// Load gambar KTP dari storage.
  Future<bool> loadKtpImage() async {
    final result = await ref.read(getKtpImageUsecaseProvider)();

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (image) {
        state = state.copyWith(ktpImage: image);
        return true;
      },
    );
  }

  /// Hapus gambar KTP (file & storage).
  Future<bool> deleteKtpImage() async {
    final result = await ref.read(deleteKtpImageUsecaseProvider)();

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(ktpImage: null);
        return true;
      },
    );
  }

  /// Simpan data form KYC ke storage.
  Future<bool> saveFormData(KtpFormEntity formData) async {
    state = state.copyWith(isLoadingSaveForm: true, error: null);

    final result = await ref.read(saveKycFormUsecaseProvider)(formData);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoadingSaveForm: false,
          error: failure.message,
        );
        return false;
      },
      (_) {
        state = state.copyWith(
          isLoadingSaveForm: false,
          kycFormData: formData,
        );
        return true;
      },
    );
  }

  /// Clear error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider untuk KYC session state.
final kycSessionProvider =
    NotifierProvider<KycSessionNotifier, KycSessionState>(
  KycSessionNotifier.new,
);
