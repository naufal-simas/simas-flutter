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
    final screenSizeType = getScreenSizeType(MediaQuery.of(context).size.width);
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    return LoadingScreen(
      isLoading: formState.isResending,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              const CustomAppBar(darkIcon: true),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isAboveMedium ? 500 : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Kode Verifikasi Pendaftaran',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Masukkan 6 karakter kode verifikasi\n(kombinasi huruf dan angka) yang telah dikirim.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGray,
                          ),
                        ),

                        const SizedBox(height: 50),

                        const OtpForm(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
