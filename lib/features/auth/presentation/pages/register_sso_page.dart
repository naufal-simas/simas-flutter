import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:simas_mobile/features/auth/presentation/providers/login_sso_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/register_sso_form.dart';

class RegisterSsoPage extends ConsumerWidget {
  const RegisterSsoPage({
    super.key,
    required this.name,
    required this.email,
    required this.tempUserId,
  });

  final String name;
  final String email;
  final String tempUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    // Listen to SSO form state for loading and errors
    ref.listen<LoginSsoFormState>(loginSsoFormProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
          ),
        );
        ref.read(loginSsoFormProvider.notifier).clearError();
      }
    });

    // Listen to auth session changes (successful registration)
    ref.listen<AuthSessionState>(authSessionProvider, (previous, next) {
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        // Registration successful - redirect to dashboard
        context.pushReplacement('/dashboard');
      }
    });

    final loginSsoState = ref.watch(loginSsoFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppLogo(darkIcon: theme.brightness == Brightness.light),
        centerTitle: true,
        surfaceTintColor: AppColors.secondaryBlue,
        elevation: 0,
        animateColor: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                  child: RegisterSsoForm(
                    name: name,
                    email: email,
                    tempUserId: tempUserId,
                    isLoading: loginSsoState.isLoading,
                    onSubmit: (noWhatsapp, namaLengkap) async {
                      final success = await ref
                          .read(loginSsoFormProvider.notifier)
                          .completeGoogleOAuth(
                            tempUserId: tempUserId,
                            noWhatsapp: noWhatsapp,
                            namaLengkap: namaLengkap,
                          );
                      return success;
                    },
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
