import 'package:flutter/material.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: kToolbarHeight,
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
          child: Align(alignment: Alignment.center, child: AppLogo()),
        ),
      ),
    );
  }
}
