import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:simas_mobile/app/config/app_config.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';
import 'package:simas_mobile/features/auth/presentation/providers/login_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/providers/login_sso_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/login_form.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  /// Flag to prevent multiple simultaneous Google sign-in attempts
  bool _isGoogleSigningIn = false;

  Future<void> _handleGoogleSignIn() async {
    // Prevent multiple simultaneous sign-in attempts
    if (_isGoogleSigningIn) return;

    setState(() => _isGoogleSigningIn = true);

    final GoogleSignIn googleSignIn = GoogleSignIn.instance;

    try {
      // Initialize Google Sign-In (must be called once)
      await googleSignIn.initialize(
        serverClientId: AppConfig.googleServerClientId,
      );

      // Trigger Google Sign-In flow
      // authenticate() returns null when user cancels the sign-in
      final GoogleSignInAccount googleAccount = await googleSignIn
          .authenticate();

      // Get authentication tokens
      final GoogleSignInAuthentication googleAuth =
          googleAccount.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        if (mounted) {
          setState(() => _isGoogleSigningIn = false);
          _showError('Gagal mendapatkan token dari Google. Silakan coba lagi.');
        }
        return;
      }

      // Call login with Google usecase
      final result = await ref
          .read(loginSsoFormProvider.notifier)
          .loginWithGoogle(
            googleToken: idToken,
            googleName: googleAccount.displayName ?? '',
            googleEmail: googleAccount.email,
          );

      if (!mounted) return;

      // Handle result based on type
      switch (result) {
        case LoginWithGoogleNeedsRegistration():
          // User baru perlu registrasi - redirect ke register-sso
          context.pushReplacement(
            '/register-sso',
            extra: {
              'name': result.googleName,
              'email': result.googleEmail,
              'tempUserId': result.tempUserId,
            },
          );
        case LoginWithGoogleSuccess():
          // Login berhasil - redirect ke dashboard
          // AuthSessionProvider sudah di-update di LoginSsoFormNotifier
          break;
        case LoginWithGoogleFailure():
          // Error sudah di-set di state dan akan ditampilkan via listener
          // Tidak perlu redirect
          break;
      }
    } on GoogleSignInException catch (e) {
      // Handle specific Google Sign-In errors
      if (mounted) {
        setState(() => _isGoogleSigningIn = false);
        _showError(_getGoogleSignInErrorMessage(e));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isGoogleSigningIn = false);
        _showError('Terjadi kesalahan. Silakan coba lagi.');
      }
    } finally {
      if (mounted) {
        setState(() => _isGoogleSigningIn = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  String _getGoogleSignInErrorMessage(dynamic e) {
    final message = e.toString().toLowerCase();
    if (message.contains('sign_in_failed') ||
        message.contains('sign_in_canceled')) {
      return 'Login Google dibatalkan.';
    }
    if (message.contains('network_error')) {
      return 'Tidak dapat terhubung ke Google. Periksa koneksi internet Anda.';
    }
    return 'Login Google gagal. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    // Listen to SSO form errors
    ref.listen<LoginSsoFormState>(loginSsoFormProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        _showError(next.error!);
        ref.read(loginSsoFormProvider.notifier).clearError();
      }
    });

    final loginFormState = ref.watch(loginFormProvider);
    final loginSsoState = ref.watch(loginSsoFormProvider);
    final isLoading = loginSsoState.isGoogleSigningIn || _isGoogleSigningIn;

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
                    'Masuk',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Masuk ke akun SIMAS Anda untuk melanjutkan',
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
                left: 16.0,
                right: 16.0,
                bottom: 24.0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isAboveMedium ? 500 : double.infinity,
                  ),
                  child: Column(
                    children: [
                      LoginForm(externalLoading: isLoading),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: OutlinedButton.icon(
                          onPressed: isLoading || loginFormState.isLoading
                              ? null
                              : _handleGoogleSignIn,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            side: const BorderSide(width: 1.5),
                          ),
                          label: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Masuk dengan Google'),
                          icon: isLoading
                              ? const SizedBox.shrink()
                              : SvgPicture.asset(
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
                              onTap: isLoading || loginFormState.isLoading
                                  ? null
                                  : () {
                                      context.push('/register');
                                    },
                              child: Text(
                                'Daftar di sini',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isLoading || loginFormState.isLoading
                                      ? AppColors.textGray
                                      : AppColors.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor:
                                      isLoading || loginFormState.isLoading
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
