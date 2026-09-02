import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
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
            (item) => Image.asset(
              item.illustrationPath,
              width: screenWidth,
              fit: BoxFit.fitHeight,
              alignment: Alignment.bottomCenter,
            ),
          )
          .toList(),
    );
  }
}
