import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
    final screenWidth = MediaQuery.sizeOf(context).width;

    return CarouselSlider(
      carouselController: controller,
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
      items: items
          .map(
            (item) => SvgPicture.asset(
              item.illustrationPath,
              width: screenWidth,
              fit: BoxFit.fitHeight,
              alignment: Alignment.bottomCenter,
              allowDrawingOutsideViewBox: true,
            ),
          )
          .toList(),
    );
  }
}

/// Teks judul + deskripsi dengan animasi fade saat slide berganti.
class OnboardingSlideText extends StatelessWidget {
  const OnboardingSlideText({
    super.key,
    required this.item,
    required this.titleColor,
    required this.descriptionColor,
  });

  final OnboardingItem item;
  final Color titleColor;
  final Color descriptionColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          key: ValueKey(item.title),
          children: [
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 20,
                color: titleColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: descriptionColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Indikator titik-titik dengan animasi lebar, menandai slide aktif.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.current,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int count;
  final int current;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: isActive ? 20 : 8,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
