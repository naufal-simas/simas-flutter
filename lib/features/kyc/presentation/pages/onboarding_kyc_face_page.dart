import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';

class OnboardingKycFacePage extends StatelessWidget {
  const OnboardingKycFacePage({super.key});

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
                  'Verifikasi Wajah Orang Tua',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pastikan wajah Anda berada di area terang dan terlihat jelas untuk proses verifikasi keamanan.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGray,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: SvgPicture.asset(
                    'assets/images/kyc_face_illustration.svg',
                    width: 250,
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: const Border(
                        bottom: BorderSide(color: AppColors.gray, width: 0.5),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0F000000),
                          blurRadius: 1,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: Color(0x0F000000),
                          blurRadius: 2,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 4,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      'Posisikan Wajah di Sini',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGray,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryBlue,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.gray),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.center_focus_weak_sharp,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Jarak ideal 30-40 cm dari layar gawai',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.buttonGrayBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 1,
                        spreadRadius: 0.5,
                      ),
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 1,
                        spreadRadius: 0,
                      ),
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 2,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Panduan Verifikasi',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const _GuideItem(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Pencahayaan Terang',
                        description: 'Beradalah di ruangan dengan cahaya merata tanpa bayangan kuat atau backlight.',
                      ),
                      const SizedBox(height: 8),
                      const _GuideItem(
                        icon: Icons.person_off_outlined,
                        title: 'Tanpa Aksesori',
                        description: 'Lepas kacamata hitam, topi, dan masker agar seluruh wajah terbaca.',
                      ),
                      const SizedBox(height: 8),
                      const _GuideItem(
                        icon: Icons.center_focus_weak_sharp,
                        title: 'Posisi Sejajar',
                        description: 'Pastikan wajah berada di tengah bingkai kamera dan menghadap lurus ke depan agar proses verifikasi berjalan lancar.',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                SizedBox(
                  height: 45,
                  child: FilledButton(
                    onPressed: () {
                      context.push('/kyc-face');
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
                    child: Text('Mulai Pindai'),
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

/// Satu item panduan: ikon + judul, lalu deskripsi yang sejajar dengan judul.
class _GuideItem extends StatelessWidget {
  const _GuideItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 28),
          child: Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              height: 20 / 12,
              fontWeight: FontWeight.w400,
              color: AppColors.textGray,
            ),
          ),
        ),
      ],
    );
  }
}
