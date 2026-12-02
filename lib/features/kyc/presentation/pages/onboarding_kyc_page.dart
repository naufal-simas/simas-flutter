import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/kyc/presentation/widgets/kyc_onboarding_card.dart';

class OnboardingKycPage extends StatelessWidget {
  const OnboardingKycPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.widthOf(context);
    final screenSizeType = getScreenSizeType(screenWidth);
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    // Horizontal inset that caps content at 500px on large screens. Padding
    // (unlike ConstrainedBox) reports correct intrinsic heights, which
    // SliverFillRemaining relies on to size the scrollable body.
    const minInset = 28.0;
    final horizontalInset = isAboveMedium
        ? math.max(minInset, (screenWidth - 500) / 2)
        : minInset;

    return Scaffold(
      backgroundColor: AppColors.cardBlue,
      appBar: AppBar(
        title: const AppLogo(),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ColoredBox(
              color: AppColors.primary,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalInset,
                  24,
                  horizontalInset,
                  25,
                ),
                child: Column(
                  spacing: 10,
                  children: [
                    Text(
                      'Verifikasi Identitas Anda',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Diperlukan untuk verifikasi identitas Anda sebagai orang tua/wali serta menjaga keamanan akun dan data anak.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalInset,
                  vertical: 25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Siapkan beberapa hal berikut sebelum memulai:',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.zinc600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        KycOnboardingCard(
                          title: 'KTP Orang Tua/Wali',
                          subtitle: 'Pastikan fisik KTP Anda (orang tua/wali) dalam keadaan jelas untuk dipindai oleh sistem.',
                        ),
                        KycOnboardingCard(
                          title: 'Pencahayaan yang Baik (Selfie)',
                          subtitle: 'Pastikan Anda (orang tua/wali) berada di ruangan dengan pencahayaan yang cukup.',
                        ),
                        KycOnboardingCard(
                          title: 'Kartu Keluarga',
                          subtitle: 'Siapkan Kartu Keluarga untuk memasukkan Nomor Induk Kependudukan (NIK) anak Anda.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 40,
                      child: FilledButton(
                        onPressed: () => context.push('/scan-ktp'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.buttonFill,
                          disabledForegroundColor: AppColors.buttonGreyText,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Verifikasi'),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 40),
                    Text.rich(
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.zinc600,
                      ),
                      const TextSpan(
                        children: [
                          TextSpan(text: 'Data Anda dan anak Anda '),
                          TextSpan(
                            text: 'dienkripsi dengan ketat',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: ' dan hanya digunakan untuk keperluan ',
                          ),
                          TextSpan(
                            text: 'verifikasi identitas',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' sesuai kebijakan privasi kami.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
