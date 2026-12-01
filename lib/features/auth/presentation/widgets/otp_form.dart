import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final _pinFocusNode = FocusNode();

  late final TapGestureRecognizer _resendOtpRecognizer;

  // Flag to track if resend link is enabled
  bool _canResend = false;

  // Pin fields switch from the idle border to the stronger border once the
  // input has been tapped (focused) for the first time.
  bool _hasPinFocused = false;

  @override
  void initState() {
    super.initState();

    _resendOtpRecognizer = TapGestureRecognizer()..onTap = _onResendOtp;

    _pinFocusNode.addListener(_onPinFocusChange);
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode
      ..removeListener(_onPinFocusChange)
      ..dispose();
    _resendOtpRecognizer.dispose();

    super.dispose();
  }

  void _onPinFocusChange() {
    if (_pinFocusNode.hasFocus && !_hasPinFocused) {
      setState(() => _hasPinFocused = true);
    }
  }

  final defaultPinTheme = PinTheme(
    width: 38,
    height: 40,
    textStyle: const TextStyle(
      fontSize: 18,
      color: Colors.black,
      fontWeight: FontWeight.w700,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.zinc200),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
      boxShadow: const [
        BoxShadow(color: Color(0x0F000000), blurRadius: 1),
        BoxShadow(
          color: Color(0x0F000000),
          offset: Offset(0, 1),
          blurRadius: 2,
        ),
        BoxShadow(
          color: Color(0x0A000000),
          offset: Offset(0, 2),
          blurRadius: 4,
        ),
      ],
    ),
  );

  /// Non-active fields after the input has been tapped.
  late final activatedPinTheme = defaultPinTheme.copyBorderWith(
    border: Border.all(color: AppColors.zinc400),
  );

  /// Gap between pin fields, with a short dash between the 3rd and 4th.
  Widget _buildPinSeparator(int index) {
    if (index != 2) return const SizedBox(width: 8);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        width: 6,
        height: 1,
        decoration: BoxDecoration(
          color: AppColors.zinc400,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }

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

    // Panggil verifyOtp - redirect akan ditangani oleh RouterNotifier saat authSessionProvider berubah
    await ref.read(otpFormProvider.notifier).verifyOtp(otpCode);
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
      }
    });

    final canResend = _canResend && !formState.isLoading;
    final timerStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      color: Colors.black,
    );

    return Column(
      children: [
        Text(
          maskedEmail.isNotEmpty
              ? 'Kode dikirim ke $maskedEmail'
              : 'Memuat email...',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w400,
            color: AppColors.zinc600,
          ),
        ),

        const SizedBox(height: 31),

        Pinput(
          controller: _pinController,
          focusNode: _pinFocusNode,
          enabled: !formState.isLoading,
          crossAxisAlignment: CrossAxisAlignment.center,
          keyboardType: TextInputType.visiblePassword,
          length: 6,
          inputFormatters: [
            UpperCaseTextFormatter(),
            FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
          ],
          textCapitalization: TextCapitalization.characters,
          defaultPinTheme: _hasPinFocused ? activatedPinTheme : defaultPinTheme,
          focusedPinTheme: defaultPinTheme.copyDecorationWith(
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          errorPinTheme: defaultPinTheme.copyDecorationWith(
            border: Border.all(color: AppColors.errorMain, width: 2),
          ),
          separatorBuilder: _buildPinSeparator,
        ),

        const SizedBox(height: 24),

        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.hourglass_top, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
            Text('Kode berlaku selama ', style: timerStyle),
            CountdownTimer(
              key: ValueKey('countdown_${formState.resendCount}'),
              seconds: formState.expiresIn ?? 300,
              threshold: 120, // Trigger onThreshold saat timer <= 120 detik
              onThreshold: () {
                // Aktifkan opsi Kirim Ulang saat timer < 120 detik
                setState(() {
                  _canResend = true;
                });
              },
              textStyle: timerStyle,
            ),
          ],
        ),

        const SizedBox(height: 31),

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
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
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

        const SizedBox(height: 8),

        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.zinc600,
            ),
            children: [
              const TextSpan(text: 'Belum dapat kode? '),
              TextSpan(
                text: 'Kirim Ulang',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: canResend ? Colors.black : AppColors.zinc400,
                ),
                recognizer: canResend ? _resendOtpRecognizer : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
