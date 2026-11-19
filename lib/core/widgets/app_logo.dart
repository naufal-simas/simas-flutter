import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 30, this.darkIcon = false});

  final double height;
  final bool darkIcon;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/icon-${darkIcon ? 'dark' : 'light'}.svg',
      height: height,
    );
  }
}
