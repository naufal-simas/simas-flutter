import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

class KycOnboardingCard extends StatelessWidget {
  const KycOnboardingCard({
    super.key,
    required this.title,
    required this.subtitle,
  });

  static const double _iconSize = 16;
  static const double _iconGap = 12;

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodySmall?.copyWith(
      color: AppColors.zinc600,
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.zinc400),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: _iconGap,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: _iconSize,
                color: AppColors.primary,
              ),
              Expanded(
                child: Text(
                  title,
                  style: baseStyle?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: _iconSize + _iconGap),
            child: Text(
              subtitle,
              style: baseStyle?.copyWith(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
