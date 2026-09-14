import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/field_label.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final identifier = _identifierController.text.trim();
      final password = _passwordController.text;

      ref.read(authProvider.notifier).login(
            identifier: identifier,
            password: password,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);

    // Listen for successful login and navigate
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        // Clear form fields
        _identifierController.clear();
        _passwordController.clear();
        // Navigate to dashboard
        context.go('/dashboard');
      }
    });

    // Show error snackbar
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
          ),
        );
        authNotifier.clearError();
      }
    });

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: 'Nomor WhatsApp/Email', required: true),

          const SizedBox(height: 5),

          Text(
            'Gunakan nomor dan email aktif yang dapat Anda daftarkan',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
              letterSpacing: 0,
            ),
          ),

          const SizedBox(height: 10),

          TextFormField(
            controller: _identifierController,
            keyboardType: TextInputType.emailAddress,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            enabled: !authState.isLoading,
            decoration: InputDecoration(
              hintText: '081234567890 atau email@domain.com',
            ),
            // validator: FormBuilderValidators.compose([ // Nanti ini di-uncoment kalau back-end asli sudah diimplementasi
            //   FormBuilderValidators.required(),
            //   (value) {
            //     final v = value?.trim() ?? '';
            //     final isEmail = FormBuilderValidators.email()(v) == null;
            //     final isPhone = RegExp(r'^[0-9+][0-9\s-]{7,}$').hasMatch(v);
            //     if (!isEmail && !isPhone) {
            //       return 'Masukkan nomor WhatsApp atau email yang valid';
            //     }
            //     return null;
            //   },
            // ]),
          ),

          const SizedBox(height: 25),

          FieldLabel(label: 'Password', required: true),

          const SizedBox(height: 5),

          Text(
            'Masukkan kata sandi (min. 8 karakter)',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
              letterSpacing: 0,
            ),
          ),

          const SizedBox(height: 10),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            enabled: !authState.isLoading,
            decoration: InputDecoration(
              hintText: 'Masukan kata sandi',
              suffixIcon: IconButton(
                onPressed: authState.isLoading
                    ? null
                    : () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(8),
            ]),
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: authState.isLoading ? null : () {},
              child: Text(
                'Lupa kata sandi?',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.textGrayField,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.textGrayField,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),

          const SizedBox(height: 50),

          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: authState.isLoading ? null : _onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.buttonFill,
                disabledForegroundColor: AppColors.buttonGreyText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                textStyle: theme.textTheme.labelLarge,
              ),
              child: authState.isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    )
                  : Text('Masuk'),
            ),
          ),
        ],
      ),
    );
  }
}
