import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/auth/business/entities/onboarding_item.dart';

class OnboardingCarousel extends StatelessWidget {
  const OnboardingCarousel({
    super.key,
    required this.items,
    required this.controller,
    required this.onPageChanged,
    required this.height,
  });

  final List<OnboardingItem> items;
  final CarouselSliderController controller;

  final void Function(int, CarouselPageChangedReason) onPageChanged;

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: OnboardingClipper(),
              child: const ColoredBox(color: AppColors.tertiaryBlue),
            ),
          ),

          Positioned.fill(
            bottom: 0,
            child: ClipPath(
              clipper: OnboardingClipper(),
              child: CarouselSlider.builder(
                itemCount: items.length,
                itemBuilder: (context, itemIndex, pageViewIndex) {
                  final item = items[itemIndex];

                  return SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: screenSizeType == ScreenSizeType.compact ? 70 : 30,
                        bottom: 0,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Image.asset(
                          item.illustrationPath,
                          fit: BoxFit.fitHeight,
                        ),
                      ),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: height,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: true,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayAnimationDuration: const Duration(milliseconds: 600),
                  autoPlayCurve: Curves.easeInOut,
                  onPageChanged: onPageChanged,
                ),
              ),
            ),
          ),

          if (screenSizeType == ScreenSizeType.compact) Positioned(
            top: 25,
            left: 0,
            right: 0,
            child: AppLogo(darkIcon: theme.brightness == Brightness.light),
          ),
        ],
      ),
    );
  }
}

class OnboardingClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.76)
      ..cubicTo(
        size.width * 0.87,
        size.height * 0.92,
        size.width * 0.67,
        size.height,
        size.width * 0.50,
        size.height,
      )
      ..cubicTo(
        size.width * 0.33,
        size.height,
        size.width * 0.13,
        size.height * 0.92,
        0,
        size.height * 0.76,
      )
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant OnboardingClipper oldClipper) {
    return false;
  }
}
