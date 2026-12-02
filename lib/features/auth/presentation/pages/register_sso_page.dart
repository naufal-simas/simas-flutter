import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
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
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
        ref.read(loginSsoFormProvider.notifier).clearError();
      }
    });

    final loginSsoState = ref.watch(loginSsoFormProvider);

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
                    'Lengkapi Data Profil',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Satu langkah lagi untuk menyelesaikan pendaftaran akun',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w400,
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
            ),
          ],
        ),
      ),
    );
  }
}
