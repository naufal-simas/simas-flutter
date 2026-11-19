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
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: AppLogo(darkIcon: true),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isAboveMedium ? 500 : double.infinity,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Verifikasi Identitas Anda',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Diperlukan untuk memverifikasi identitas Anda sebagai orang tua/wali serta menjaga keamanan akun dan data anak.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGray,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Siapkan beberapa hal berikut sebelum memulai:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 10),
                KycOnboardingCard(
                  icon: Icons.check_circle_outline,
                  title: 'KTP Orang Tua/Wali',
                  subtitle: 'Pastikan fisik KTP Anda (orang tua/wali) dalam keadaan jelas untuk dipindai oleh sistem.',
                ),
                const SizedBox(height: 10),
                KycOnboardingCard(
                  icon: Icons.check_circle_outline,
                  title: 'Pencahayaan yang Baik (Selfie)',
                  subtitle: 'Pastikan Anda (orang tua/wali) berada di ruangan terang untuk proses verifikasi pemindaian wajah.',
                ),
                const SizedBox(height: 10),
                KycOnboardingCard(
                  icon: Icons.check_circle_outline,
                  title: 'Kartu Keluarga',
                  subtitle: 'Siapkan Kartu Keluarga untuk memasukkan Nomor Induk Kependudukan (NIK) anak Anda.',
                ),
                const SizedBox(height: 30),
                SizedBox(
                  height: 45,
                  child: FilledButton(
                    onPressed: () {
                      context.push('/scan-ktp');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.buttonFill,
                      disabledForegroundColor: AppColors.buttonGreyText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: theme.textTheme.labelLarge,
                    ),
                    child: Text('Mulai Verifikasi'),
                  ),
                ),
                const SizedBox(height: 20),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textGray,
                    ),
                    children: [
                      TextSpan(text: 'Data Anda dan anak Anda '),
                      TextSpan(
                        text: 'dienkripsi dengan ketat ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      TextSpan(text: 'dan hanya digunakan untuk keperluan '),
                      TextSpan(
                        text: 'verifikasi identitas ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      TextSpan(text: 'sesuai kebijakan privasi kami.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
