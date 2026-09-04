import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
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
      illustrationPath: 'assets/images/onboarding-avatar-1.png',
      title: 'Rekapan Kehadiran Lebih Teratur',
      description: 'Lihat riwayat kehadiran siswa dalam satu tempat dan buat rekap dengan lebih cepat',
    ),
    OnboardingItem(
      illustrationPath: 'assets/images/onboarding-avatar-2.png',
      title: 'Kelola Kehadiran Siswa Lebih Praktis',
      description: 'Catat absensi kelas dan pantau kehadiran siswa langsung melalui SIMAS',
    ),
    OnboardingItem(
      illustrationPath: 'assets/images/onboarding-avatar-3.png',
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
        context.push('/tos');
      };
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: _buildCompactLayout(context)));
  }

  Widget _buildCompactLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final carouselHeight = constraints.maxHeight * 0.6;

        return Column(
          children: [
            OnboardingCarousel(
              items: onboardingItems,
              controller: _carouselController,
              onPageChanged: _onPageChanged,
              height: carouselHeight - 50,
            ),

            const SizedBox(height: 20),

            OnboardingSlideText(
              item: onboardingItems[_currentIndex],
              titleColor: _AppColors.textPrimary,
              descriptionColor: _AppColors.textSecondary,
            ),

            const SizedBox(height: 20),

            _buildPageIndicator(),

            // const Spacer(),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 400),
                    child: _buildButtons(context),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onPageChanged(int index, CarouselPageChangedReason reason) {
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _buildPageIndicator() {
    return OnboardingPageIndicator(
      count: onboardingItems.length,
      current: _currentIndex,
      activeColor: _AppColors.primary,
      inactiveColor: _AppColors.indicatorInactive,
    );
  }

  Widget _buildButtons(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      height: 45,
      child: OutlinedButton(
        onPressed: () {
          context.push('/login');
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: _AppColors.primary,
          side: const BorderSide(color: _AppColors.primary, width: 1.5),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          textStyle: theme.textTheme.labelLarge,
        ),
        child: const Text('Lanjutkan'),
      ),
    );
  }
}
