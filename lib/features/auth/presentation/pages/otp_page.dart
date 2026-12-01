import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/custom_app_bar.dart';
import 'package:simas_mobile/core/widgets/loading_screen.dart';
import 'package:simas_mobile/features/auth/presentation/providers/otp_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/otp_form.dart';

class OtpPage extends ConsumerWidget {
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final formState = ref.watch(otpFormProvider);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    return LoadingScreen(
      isLoading: formState.isResending,
      child: Scaffold(
        backgroundColor: AppColors.cardBlue,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CustomAppBar(
                darkIcon: false,
                backgroundColor: AppColors.primary,
              ),
              ColoredBox(
                color: AppColors.primary,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                  child: Column(
                    children: [
                      Text(
                        'Verifikasi Email',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Masukkan kode untuk memverifikasi email Anda',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: _CurvedHeadPainter()),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isAboveMedium ? 500 : double.infinity,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 28,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Masukkan 6 kode verifikasi\n(kombinasi huruf dan angka) yang telah dikirim.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.zinc600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const OtpForm(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints the bottom of the green header behind the OTP card: the green
/// fill ends in a downward curve, below which the light page background
/// starts (Figma "Card Onboarding" shape, 393pt-wide frame).
class _CurvedHeadPainter extends CustomPainter {
  const _CurvedHeadPainter();

  /// Distance from the card's top edge to where the curve meets the screen sides.
  static const double _edgeY = 132;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final background = Path()
      ..moveTo(width, _edgeY)
      ..cubicTo(
        width * 0.8155,
        _edgeY + 114.2,
        width * 0.2583,
        _edgeY + 116.7,
        0,
        _edgeY,
      )
      ..lineTo(0, size.height)
      ..lineTo(width, size.height)
      ..close();

    canvas
      ..drawRect(
        Rect.fromLTWH(0, 0, width, _edgeY + 120),
        Paint()..color = AppColors.primary,
      )
      ..drawPath(
        background.shift(const Offset(0, -6)),
        Paint()
          ..color = const Color(0x08000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawPath(background, Paint()..color = AppColors.cardBlue);
  }

  @override
  bool shouldRepaint(_CurvedHeadPainter oldDelegate) => false;
}
