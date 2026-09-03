import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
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

    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        debugPrint('TOS Clicked');
      };
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));

    return Scaffold(
      body: SafeArea(
        child: screenSizeType == ScreenSizeType.compact
            ? _buildCompactLayout(context)
            : _buildExpandedLayout(context),
      ),
    );
  }

  Widget _buildCompactLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final carouselHeight = constraints.maxHeight * 0.55;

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

            const Spacer(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildButtons(context),
            ),

            _buildTerms(context),

            SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildExpandedLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildExpandedLeftPanel(context)),

        Expanded(child: _buildExpandedRightPanel(context)),
      ],
    );
  }

  Widget _buildExpandedLeftPanel(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final carouselHeight = constraints.maxHeight * 0.60;
        final remainedHeight = (constraints.maxHeight - carouselHeight - 20).clamp(0.0, double.infinity);

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                OnboardingCarousel(
                  items: onboardingItems,
                  controller: _carouselController,
                  onPageChanged: _onPageChanged,
                  height: carouselHeight,
                ),

                SizedBox(height: 20),

                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: remainedHeight,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: OnboardingSlideText(
                          item: onboardingItems[_currentIndex],
                          titleColor: _AppColors.textPrimary,
                          descriptionColor: _AppColors.textSecondary,
                        ),
                      ),
                      
                      const SizedBox(height: 20),

                      _buildPageIndicator(),
                      
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExpandedRightPanel(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          _buildAppLogo(50),

          SizedBox(height: 36),

          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: _buildButtons(context),
          ),

          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: _buildTerms(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAppLogo(double height) {
    return SvgPicture.asset('assets/icons/icon-text.svg', height: height);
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

    return Column(
      spacing: 12,
      children: [
        SizedBox(
          width: double.infinity,
          height: 45,
          child: FilledButton(
            onPressed: () {
              debugPrint('Navigate to Login');
            },
            style: FilledButton.styleFrom(
              backgroundColor: _AppColors.primary,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: const Text('Masuk'),
          ),
        ),

        SizedBox(
          width: double.infinity,
          height: 45,
          child: OutlinedButton(
            onPressed: () {
              debugPrint('Navigate to Register');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: _AppColors.primary,
              side: const BorderSide(color: _AppColors.primary, width: 1.5),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: const Text('Daftar'),
          ),
        ),
      ],
    );
  }

  Widget _buildTerms(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: theme.textTheme.bodySmall?.copyWith(
            color: _AppColors.textSecondary,
          ),
          children: [
            const TextSpan(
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
            const TextSpan(text: ' SIMAS.'),
          ],
        ),
      ),
    );
  }
}
