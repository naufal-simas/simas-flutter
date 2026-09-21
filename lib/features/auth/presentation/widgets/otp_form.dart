import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/utils/common_input_formatter.dart';
import 'package:simas_mobile/core/widgets/countdown_timer.dart';
import 'package:simas_mobile/features/auth/presentation/providers/otp_form_provider.dart';

class OtpForm extends ConsumerStatefulWidget {
  const OtpForm({super.key});

  @override
  ConsumerState<OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends ConsumerState<OtpForm> {
  final _pinController = TextEditingController();

  late final TapGestureRecognizer _resendOtpRecognizer;

  // Flag to track if resend link is enabled
  bool _canResend = false;

  @override
  void initState() {
    super.initState();

    _resendOtpRecognizer = TapGestureRecognizer()
      ..onTap = _canResend ? _onResendOtp : null;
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
    textStyle: const TextStyle(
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

  void _onResendOtp() async {
    await ref.read(otpFormProvider.notifier).resendOtp();
  }

  void _onVerify() async {
    final otpCode = _pinController.text.trim();
    if (otpCode.length != 6) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan 6 karakter kode verifikasi'),
          backgroundColor: AppColors.errorMain,
        ),
      );
      return;
    }

    final success = await ref.read(otpFormProvider.notifier).verifyOtp(otpCode);

    if (success && mounted) {
      // Navigate to dashboard after successful verification
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(otpFormProvider);
    final maskedEmail = ref.read(otpFormProvider.notifier).getMaskedEmail();

    // Listen for errors and show snackbar
    ref.listen<OtpFormState>(otpFormProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.errorMain,
          ),
        );
        ref.read(otpFormProvider.notifier).clearError();
      }

      // Show success message for resend
      if (next.resendMessage != null &&
          previous?.resendMessage != next.resendMessage) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.resendMessage!),
            backgroundColor: AppColors.primary,
          ),
        );
        // Clear OTP input when resend succeeds
        _pinController.clear();
        setState(() {
          _canResend = false;
        });
        _resendOtpRecognizer.onTap = _canResend ? _onResendOtp : null;
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.gray),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Text(
                maskedEmail.isNotEmpty
                    ? 'Kode dikirim ke $maskedEmail'
                    : 'Memuat email...',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.buttonGreyText,
                ),
              ),

              const SizedBox(height: 15),

              Pinput(
                controller: _pinController,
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
                        color: _canResend
                            ? AppColors.primary
                            : AppColors.buttonGreyText,
                        decorationColor: _canResend
                            ? AppColors.primary
                            : AppColors.buttonGreyText,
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
                  const Icon(
                    Icons.hourglass_top,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Kode berlaku selama ',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CountdownTimer(
                    key: ValueKey('countdown_${formState.resendCount}'),
                    seconds: formState.expiresIn ?? 300,
                    threshold:
                        120, // Trigger onThreshold saat timer <= 120 detik
                    onThreshold: () {
                      // Aktifkan opsi Kirim Ulang saat timer < 120 detik
                      setState(() {
                        _canResend = true;
                      });
                      // Update recognizer
                      _resendOtpRecognizer.onTap = _canResend
                          ? _onResendOtp
                          : null;
                    },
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
            onPressed: formState.isLoading ? null : _onVerify,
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
            child: formState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Verifikasi'),
          ),
        ),
      ],
    );
  }
}
