import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      body: Center(
        child: SvgPicture.asset(
          'assets/icons/simas-${theme.brightness == Brightness.light ? 'dark' : 'light'}-logo.svg',
          height: 120,
        ),
      ),
    );
  }
}
