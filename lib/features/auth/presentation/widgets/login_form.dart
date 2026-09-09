import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            decoration: InputDecoration(
              hintText: '081234567890 atau email@domain.com',
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              (value) {
                final v = value?.trim() ?? '';
                final isEmail = FormBuilderValidators.email()(v) == null;
                final isPhone = RegExp(r'^[0-9+][0-9\s-]{7,}$').hasMatch(v);
                if (!isEmail && !isPhone) {
                  return 'Masukkan nomor WhatsApp atau email yang valid';
                }
                return null;
              },
            ]),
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
              FormBuilderValidators.minLength(8),
            ]),
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {},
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
              onPressed: () => _formKey.currentState?.validate(),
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
              child: Text('Masuk'),
            ),
          ),
        ],
      ),
    );
  }
}
