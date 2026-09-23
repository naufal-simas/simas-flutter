import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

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
                'Masuk',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Masuk ke akun SIMAS Anda untuk melanjutkan.',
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
                      LoginForm(),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            side: BorderSide(width: 1.5),
                          ),
                          label: Text('Masuk dengan Google'),
                          icon: SvgPicture.asset(
                            'assets/icons/google-icon.svg',
                            height: 16,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Align(
                        alignment: Alignment.center,
                        child: Wrap(
                          children: [
                            Text(
                              'Belum punya akun SIMAS? ',
                              style: theme.textTheme.bodyMedium,
                            ),
                            InkWell(
                              onTap: () {
                                context.push('/register');
                              },
                              child: Text(
                                'Daftar di sini',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.primary,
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
