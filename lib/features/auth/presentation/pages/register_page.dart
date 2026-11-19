import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/auth/presentation/providers/register_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/register_form.dart';

class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    final formState = ref.watch(registerFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppLogo(darkIcon: true),
        centerTitle: true,
        surfaceTintColor: AppColors.secondaryBlue,
        elevation: 0,
        animateColor: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Daftar',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Lengkapi data berikut untuk membuat akun SIMAS.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 50),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isAboveMedium ? 500 : double.infinity,
                  ),
                  child: Column(
                    children: [
                      RegisterForm(),

                      const SizedBox(height: 20),

                      Align(
                        alignment: Alignment.center,
                        child: Wrap(
                          children: [
                            Text(
                              'Sudah punya akun SIMAS? ',
                              style: theme.textTheme.bodyMedium,
                            ),
                            InkWell(
                              onTap: formState.isLoading ? null : () => context.pop(),
                              child: Text(
                                'Masuk di sini',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: formState.isLoading ? AppColors.textGray : AppColors.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: formState.isLoading ? AppColors.textGray : AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
