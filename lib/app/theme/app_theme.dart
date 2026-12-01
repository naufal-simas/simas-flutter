import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

class AppTheme {
  static const _zeroSpacing = TextStyle(letterSpacing: 0);

  /// Overrides only letterSpacing; ThemeData merges this onto Flutter's
  /// default text theme, so sizes, weights and heights stay default.
  static const _textTheme = TextTheme(
    displayLarge: _zeroSpacing,
    displayMedium: _zeroSpacing,
    displaySmall: _zeroSpacing,
    headlineLarge: _zeroSpacing,
    headlineMedium: _zeroSpacing,
    headlineSmall: _zeroSpacing,
    titleLarge: _zeroSpacing,
    titleMedium: _zeroSpacing,
    titleSmall: _zeroSpacing,
    bodyLarge: _zeroSpacing,
    bodyMedium: _zeroSpacing,
    bodySmall: _zeroSpacing,
    labelLarge: _zeroSpacing,
    labelMedium: _zeroSpacing,
    labelSmall: _zeroSpacing,
  );

  static final lightTheme = ThemeData(
    fontFamily: 'Inter',
    brightness: Brightness.light,
    textTheme: _textTheme,
    primaryTextTheme: _textTheme,
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: AppColors.textGrayField, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.buttonGrayBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.errorMain2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.errorMain),
      ),
    ),
  );
}
