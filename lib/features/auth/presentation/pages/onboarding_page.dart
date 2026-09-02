import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:simas_mobile/features/auth/business/entities/onboarding_item.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/onboarding_carousel.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/onboarding_page_indicator.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/onboarding_slide_text.dart';

abstract final class _AppColors {
  static const primary = Color(0xFF1A9E8F);
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF6B6B6B);
  static const indicatorInactive = Color(0xFFB0C4C1);
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final List<OnboardingItem> onboardingItems = [
    OnboardingItem(
      illustrationPath: 'assets/images/onboarding-1.png',
      title: 'Rekapan Kehadiran Lebih Teratur',
      description: 'Lihat riwayat kehadiran siswa dalam satu tempat dan buat rekap dengan lebih cepat',
    ),
    OnboardingItem(
      illustrationPath: 'assets/images/onboarding-2.png',
      title: 'Kelola Kehadiran Siswa Lebih Praktis',
      description: 'Catat absensi kelas dan pantau kehadiran siswa langsung melalui SIMAS',
    ),
    OnboardingItem(
      illustrationPath: 'assets/images/onboarding-3.png',
      title: 'Pantau Aktivitas Anak dengan Mudah',
      description: 'Dapatkan informasi kehadiran anak dari waktu tiba hingga aktivitasnya di sekolah',
    ),
  ];

  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _currentIndex = 0;

  late final TapGestureRecognizer _termsRecognizer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        // TODO: navigasi ke halaman TOS
        debugPrint('TOS Clicked');
      };
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _termsRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: SvgPicture.asset('assets/icons/icon-text.svg', height: 25),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final carouselHeight = constraints.maxHeight * 0.55;

          return Column(
            children: [
              OnboardingCarousel(
                items: onboardingItems,
                controller: _carouselController,
                onPageChanged: (int index, CarouselPageChangedReason _) =>
                    setState(() => _currentIndex = index),
                height: carouselHeight,
              ),
              const SizedBox(height: 10),
              OnboardingSlideText(
                item: onboardingItems[_currentIndex],
                titleColor: _AppColors.textPrimary,
                descriptionColor: _AppColors.textSecondary,
              ),
              const SizedBox(height: 20),
              OnboardingPageIndicator(
                count: onboardingItems.length,
                current: _currentIndex,
                activeColor: _AppColors.primary,
                inactiveColor: _AppColors.indicatorInactive,
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: FilledButton(
                          onPressed: () {
                            // TODO: navigasi ke halaman login
                            debugPrint('Navigate to Login');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            textStyle: theme.textTheme.labelLarge,
                          ),
                          child: const Text('Masuk'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: OutlinedButton(
                          onPressed: () {
                            // TODO: navigasi ke halaman daftar
                            debugPrint('Navigate to Register');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _AppColors.primary,
                            side: const BorderSide(
                              color: _AppColors.primary,
                              width: 1.5,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            textStyle: theme.textTheme.labelLarge,
                          ),
                          child: const Text('Daftar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: 'Dengan masuk atau mendaftar, Anda menyetujui ',
                      ),
                      TextSpan(
                        text: 'Ketentuan Layanan dan Kebijakan Privasi',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _AppColors.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: _AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                        recognizer: _termsRecognizer,
                      ),
                      TextSpan(text: ' SIMAS.'),
                    ],
                  ),
                ),
              ),

              // Hormati safe area bawah (home indicator, dsb)
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
            ],
          );
        },
      ),
    );
  }
}
