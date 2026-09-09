import 'package:flutter/material.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/register_sso_form.dart';

class RegisterSsoPage extends StatelessWidget {
  const RegisterSsoPage({
    super.key,
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  final String name;
  final String email;
  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    return Scaffold(
      appBar: AppBar(
        title: AppLogo(),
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
                'Lengkapi Data Profil',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tinggal satu langkah lagi untuk menyelesaikan pendaftaran akun SIMAS Anda.',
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
                      RegisterSsoForm(
                        name: name,
                        email: email,
                        phoneNumber: phoneNumber,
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
