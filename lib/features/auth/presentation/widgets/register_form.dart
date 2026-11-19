import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/features/auth/presentation/providers/otp_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/providers/register_form_provider.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/field_label.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/phone_form_field.dart';

class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm({super.key});

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _acceptedTerms = false;

  late final TapGestureRecognizer _termsRecognizer;

  @override
  void initState() {
    super.initState();

    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        context.push('/tos');
      };
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _termsRecognizer.dispose();

    super.dispose();
  }

  void _onSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Format phone number: remove dashes and prepend country code
      final phoneNumber = '62${_phoneController.text.replaceAll('-', '')}';

      final success = await ref.read(registerFormProvider.notifier).register(
            namaLengkap: _nameController.text.trim(),
            email: _emailController.text.trim().toLowerCase(),
            noWhatsapp: phoneNumber,
            password: _passwordController.text,
            confirmPassword: _confirmationController.text,
            setujuiKebijakan: _acceptedTerms,
          );

      if (success && mounted) {
        // Set email dan expiresIn ke otpFormProvider sebelum navigasi
        final formState = ref.read(registerFormProvider);
        final email = formState.successEmail;
        final expiresIn = formState.expiresIn;

        if (email != null) {
          // Set ke otpFormProvider
          ref.read(otpFormProvider.notifier).setEmail(email);
          if (expiresIn != null) {
            ref.read(otpFormProvider.notifier).setExpiresIn(expiresIn);
          }
          // Navigate to OTP page
          context.push('/otp-register-email');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(registerFormProvider);

    // Listen for errors and show snackbar
    ref.listen<RegisterFormState>(registerFormProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.errorMain,
          ),
        );
        ref.read(registerFormProvider.notifier).clearError();
      }
    });

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: 'Nama Lengkap', required: true),
          const SizedBox(height: 5),
          Text(
            'Masukkan nama orang tua/wali sesuai ID card.',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _nameController,
            enabled: !formState.isLoading,
            textCapitalization: TextCapitalization.words,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.name,
            decoration: const InputDecoration(hintText: 'Contoh: John Doe'),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(3),
            ]),
          ),

          const SizedBox(height: 25),

          FieldLabel(label: 'Email', required: true),
          const SizedBox(height: 5),
          Text(
            'Gunakan email yang dapat Anda akses',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _emailController,
            enabled: !formState.isLoading,
            keyboardType: TextInputType.emailAddress,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(
              hintText: 'Contoh: email@domain.com',
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.email(),
            ]),
          ),

          const SizedBox(height: 25),

          FieldLabel(label: 'Nomor WhatsApp', required: true),
          const SizedBox(height: 5),
          Text(
            'Gunakan nomor aktif yang dapat Anda akses',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          PhoneFormField(
            enabled: !formState.isLoading,
            textEditingController: _phoneController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),

          const SizedBox(height: 25),

          FieldLabel(label: 'Kata Sandi', required: true),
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
            enabled: !formState.isLoading,
            obscureText: _obscurePassword,
            keyboardType: TextInputType.visiblePassword,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              hintText: 'Masukan kata sandi',
              suffixIcon: IconButton(
                onPressed: () {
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
              FormBuilderValidators.password(),
            ]),
          ),

          const SizedBox(height: 25),

          FieldLabel(label: 'Konfirmasi Kata Sandi', required: true),
          const SizedBox(height: 5),
          Text(
            'Masukkan ulang kata sandi',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _confirmationController,
            enabled: !formState.isLoading,
            obscureText: _obscureConfirmation,
            keyboardType: TextInputType.visiblePassword,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              hintText: 'Masukan konfirmasi kata sandi',
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscureConfirmation = !_obscureConfirmation);
                },
                icon: Icon(
                  _obscureConfirmation
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            validator: (value) {
              final requiredError = FormBuilderValidators.required()(value);
              if (requiredError != null) return requiredError;
              if (value != _passwordController.text) {
                return 'Konfirmasi kata sandi tidak sama';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptedTerms,
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  side: const BorderSide(
                    color: AppColors.buttonGrayBorder,
                    width: 1.5,
                  ),

                  onChanged: formState.isLoading ? null : (value) async {
                    if (_acceptedTerms == true) {
                      setState(() => _acceptedTerms = false);
                      return;
                    }

                    final result = await context.push<bool?>('/tos?return_agreement=true');

                    if (result == true) {
                      setState(() => _acceptedTerms = true);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Syarat dan Kebijakan',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.textGray,
                          letterSpacing: 0,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Dengan menyetujui opsi ini, Anda membaca dan menyetujui ',
                          ),
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: formState.isLoading ? AppColors.textGray : AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: formState.isLoading ? AppColors.textGray : AppColors.primary,
                            ),
                            recognizer: formState.isLoading ? null : _termsRecognizer,
                          ),
                          const TextSpan(
                            text: ' serta Kebijakan Privasi SIMAS untuk pemrosesan data identitas Anda.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: _acceptedTerms && !formState.isLoading
                  ? _onSubmit
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.buttonFill,
                disabledForegroundColor: AppColors.buttonGreyText,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                textStyle: theme.textTheme.labelLarge,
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
                  : const Text('Lanjutkan'),
            ),
          ),
        ],
      ),
    );
  }
}
