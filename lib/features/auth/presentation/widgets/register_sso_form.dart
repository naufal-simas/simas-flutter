import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/utils/phone_number_utils.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/field_label.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/phone_form_field.dart';

class RegisterSsoForm extends ConsumerStatefulWidget {
  const RegisterSsoForm({
    super.key,
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  final String name;
  final String email;
  final String phoneNumber;

  @override
  ConsumerState<RegisterSsoForm> createState() => _RegisterSsoFormState();
}

class _RegisterSsoFormState extends ConsumerState<RegisterSsoForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _acceptedTerms = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(
      text: formatPhoneNumberWithStrip(
        widget.phoneNumber.replaceFirst(RegExp(r'^\+?62'), ''),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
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
            textCapitalization: TextCapitalization.words,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(hintText: 'John Doe'),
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
            readOnly: true,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: AppColors.textGrayField),
            decoration: InputDecoration(
              fillColor: AppColors.cardGray,
              filled: true,
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide(color: AppColors.buttonGrayBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide(color: AppColors.buttonGrayBorder),
              ),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(3),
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
            textEditingController: _phoneController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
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
                  onChanged: (value) {
                    setState(() => _acceptedTerms = value ?? false);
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
                        children: const [
                          TextSpan(
                            text: 'Dengan menyetujui opsi ini, Anda membaca dan menyetujui ',
                          ),
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                          TextSpan(text: ' serta '),
                          TextSpan(
                            text: 'Kebijakan Privasi',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                          TextSpan(
                            text:
                                ' SIMAS untuk pemrosesan data identitas Anda.',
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
              onPressed: _acceptedTerms
                  ? () => _formKey.currentState?.validate()
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                textStyle: theme.textTheme.labelLarge,
              ),
              child: const Text('Lanjutkan'),
            ),
          ),
        ],
      ),
    );
  }
}
