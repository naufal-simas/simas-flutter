import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key, this.darkIcon = false});

  final bool darkIcon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: kToolbarHeight,
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.center,
            child: AppLogo(darkIcon: darkIcon),
          ),
        ),
      ),
    );
  }
}
