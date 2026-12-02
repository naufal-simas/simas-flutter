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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: AppLogo(darkIcon: false),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        scrolledUnderElevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.only(top: 24),
              decoration: BoxDecoration(color: AppColors.primary),
              child: Column(
                children: [
                  Text(
                    'Daftar',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Lengkapi data berikut untuk membuat akun',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    height: 25,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                left: 28.0,
                right: 28.0,
                bottom: 24.0,
              ),
              child: Center(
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
                              onTap: formState.isLoading
                                  ? null
                                  : () => context.pop(),
                              child: Text(
                                'Masuk di sini',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: formState.isLoading
                                      ? AppColors.textGray
                                      : AppColors.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: formState.isLoading
                                      ? AppColors.textGray
                                      : AppColors.primary,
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
            ),
          ],
        ),
      ),
    );
  }
}
