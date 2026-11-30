import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/core/widgets/loading_screen.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_image_entity.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_provider_dependencies.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_session_provider.dart';
import 'package:simas_mobile/features/kyc/presentation/widgets/kyc_ktp_form.dart';

class KycKtpPage extends ConsumerStatefulWidget {
  const KycKtpPage({super.key});

  @override
  ConsumerState<KycKtpPage> createState() => _KycKtpPageState();
}

class _KycKtpPageState extends ConsumerState<KycKtpPage> {
  KtpImageEntity? _ktpImage;
  Map<String, dynamic>? _ocrData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAndScan();
  }

  Future<void> _loadAndScan() async {
    // 1. Load KtpImage from storage
    final loadSuccess = await ref
        .read(kycSessionProvider.notifier)
        .loadKtpImage();

    if (!mounted) return;

    if (!loadSuccess) {
      // No image found, navigate back to scan
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat gambar KTP. Silakan scan ulang.'),
          backgroundColor: Colors.red,
        ),
      );
      context.pushReplacement('/scan-ktp');
      return;
    }

    // Get the loaded image
    final ktpImage = ref.read(kycSessionProvider).ktpImage;
    if (ktpImage == null) {
      if (mounted) {
        context.pushReplacement('/scan-ktp');
      }
      return;
    }

    setState(() {
      _ktpImage = ktpImage;
    });

    // 2. Check if image file exists
    final file = File(ktpImage.imagePath);
    if (!await file.exists()) {
      // Image file deleted, clear storage and go back
      await ref.read(kycSessionProvider.notifier).deleteKtpImage();
      if (mounted) {
        context.pushReplacement('/scan-ktp');
      }
      return;
    }

    // 3. Call OCR scan
    await _scanKtp(ktpImage.imagePath);
  }

  Future<void> _scanKtp(String imagePath) async {
    setState(() => _isLoading = true);

    final result = await ref.read(scanKtpUsecaseProvider)(imagePath);

    if (!mounted) return;

    result.fold(
      (failure) {
        // OCR failed - delete image and navigate back
        setState(() {
          _isLoading = false;
        });

        // Show error dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Gagal Memindai KTP'),
            content: Text(failure.message),
            actions: [
              TextButton(
                onPressed: () async {
                  // Close dialog first
                  Navigator.of(dialogContext).pop();

                  // Delete failed image before going back to scan
                  await ref.read(kycSessionProvider.notifier).deleteKtpImage();

                  if (mounted) {
                    context.pushReplacement('/scan-ktp');
                  }
                },
                child: const Text('Scan Ulang'),
              ),
            ],
          ),
        );
      },
      (data) {
        // OCR success - populate form
        setState(() {
          _isLoading = false;
          _ocrData = data;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    return LoadingScreen(
      isLoading: _isLoading,
      child: PopScope(
        canPop: !_isLoading,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) {
            await ref.read(kycSessionProvider.notifier).deleteKtpImage();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: AppLogo(darkIcon: true),
            centerTitle: true,
            surfaceTintColor: AppColors.secondaryBlue,
            elevation: 0,
            animateColor: true,
            leading: BackButton(
              onPressed: () {
                if (context.mounted) {
                  context.pop();
                }
              },
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isAboveMedium ? 500 : double.infinity,
                ),
                child: Column(
                  children: [
                    Text(
                      'Verifikasi Data',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Mohon verifikasi data kamu dan pastikan semua informasi sudah benar serta sesuai dengan KTP',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Display KTP image from path
                    if (_ktpImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_ktpImage!.imagePath),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 200,
                              color: Colors.grey[200],
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Retry button
                    SizedBox(
                      height: 40,
                      width: 135,
                      child: OutlinedButton(
                        onPressed: () async {
                          await ref
                              .read(kycSessionProvider.notifier)
                              .deleteKtpImage();
                          if (context.mounted) {
                            context.pushReplacement('/scan-ktp');
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Ambil Ulang'),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // KYC Form with OCR data
                    KycKtpForm(
                      initialOcrData: _ocrData,
                      onSubmit: _handleFormSubmit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleFormSubmit(KtpFormEntity formData) async {
    final success = await ref
        .read(kycSessionProvider.notifier)
        .saveFormData(formData);

    if (!mounted) return;

    if (success) {
      context.go('/onboarding-kyc-face');
    } else {
      final error = ref.read(kycSessionProvider).error;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Gagal menyimpan data.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
