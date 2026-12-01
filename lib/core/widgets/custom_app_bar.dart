import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key, this.darkIcon = false, this.backgroundColor});

  final bool darkIcon;

  /// Fills the bar including the status bar area, and the status bar color
  /// and icon brightness follow it. When null the bar stays transparent so it
  /// can overlay content (e.g. the KYC camera preview) and the status bar
  /// style is left untouched.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final color = backgroundColor;

    final bar = ColoredBox(
      color: color ?? Colors.transparent,
      child: SafeArea(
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
      ),
    );

    if (color == null) return bar;

    final isDarkBackground =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    final baseStyle = isDarkBackground
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar only, so the navigation bar keeps its current style.
      value: SystemUiOverlayStyle(
        statusBarColor: color,
        statusBarBrightness: baseStyle.statusBarBrightness,
        statusBarIconBrightness: baseStyle.statusBarIconBrightness,
        systemStatusBarContrastEnforced: false,
      ),
      child: bar,
    );
  }
}
