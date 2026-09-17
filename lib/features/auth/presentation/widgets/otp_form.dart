import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/utils/common_input_formatter.dart';
import 'package:simas_mobile/core/widgets/countdown_timer.dart';

class OtpForm extends ConsumerStatefulWidget {
  const OtpForm({super.key});

  @override
  ConsumerState<OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends ConsumerState<OtpForm> {
  final _pinController = TextEditingController();

  late final TapGestureRecognizer _resendOtpRecognizer;

  @override
  void initState() {
    super.initState();

    _resendOtpRecognizer = TapGestureRecognizer()..onTap = () {};
  }

  @override
  void dispose() {
    _pinController.dispose();
    _resendOtpRecognizer.dispose();

    super.dispose();
  }

  final defaultPinTheme = PinTheme(
    width: 38,
    height: 40,
    textStyle: TextStyle(
      fontSize: 18,
      color: AppColors.dark,
      fontWeight: FontWeight.w700,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.buttonGrayBorder),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.gray),
          ),
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Text(
                'Kode dikirim ke a***@gmail.com',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.buttonGreyText,
                ),
              ),

              const SizedBox(height: 15),

              Pinput(
                crossAxisAlignment: CrossAxisAlignment.center,
                keyboardType: TextInputType.visiblePassword,
                length: 6,
                inputFormatters: [
                  UpperCaseTextFormatter(),
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
                ],
                textCapitalization: TextCapitalization.characters,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: defaultPinTheme.copyDecorationWith(
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                errorPinTheme: defaultPinTheme.copyDecorationWith(
                  border: Border.all(color: AppColors.errorMain, width: 2),
                ),
              ),

              const SizedBox(height: 15),

              RichText(
                text: TextSpan(
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.buttonGreyText,
                  ),
                  children: [
                    const TextSpan(text: 'Belum dapat kode? '),
                    TextSpan(
                      text: 'Kirim Ulang',
                      style: TextStyle(
                        color: AppColors.dark,
                        decorationColor: AppColors.dark,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: _resendOtpRecognizer,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(Icons.hourglass_top, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Kode berlaku selama ',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CountdownTimer(
                    seconds: 180,
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 35),

        SizedBox(
          width: double.infinity,
          height: 45,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.buttonFill,
              disabledForegroundColor: AppColors.buttonGreyText,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: Text('Verifikasi'),
          ),
        ),
      ],
    );
  }
}
