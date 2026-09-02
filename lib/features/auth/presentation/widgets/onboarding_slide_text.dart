import 'package:flutter/material.dart';
import 'package:simas_mobile/features/auth/business/entities/onboarding_item.dart';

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
