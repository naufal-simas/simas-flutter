import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/field_label.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/phone_form_field.dart';

class RegisterSsoForm extends StatefulWidget {
  const RegisterSsoForm({
    super.key,
    required this.name,
    required this.email,
    required this.tempUserId,
    this.isLoading = false,
    required this.onSubmit,
  });

  final String name;
  final String email;
  final String tempUserId;
  final bool isLoading;
  final Future<bool> Function(String noWhatsapp, String namaLengkap) onSubmit;

  @override
  State<RegisterSsoForm> createState() => _RegisterSsoFormState();
}

class _RegisterSsoFormState extends State<RegisterSsoForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _acceptedTerms = false;
  bool _isSubmitting = false;

  late final TapGestureRecognizer _termsRecognizer;

  @override
  void initState() {
    super.initState();

    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        context.push('/tos');
      };

    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_acceptedTerms) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final noWhatsapp = '62${_phoneController.text.replaceAll('-', '')}';

      await widget.onSubmit(noWhatsapp, _nameController.text.trim());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = widget.isLoading || _isSubmitting;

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
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _nameController,
            enabled: !isLoading,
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
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _emailController,
            enabled: false,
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
              disabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide(color: AppColors.buttonGrayBorder),
              ),
            ),
          ),
          const SizedBox(height: 25),
          FieldLabel(label: 'Nomor WhatsApp', required: true),
          const SizedBox(height: 5),
          Text(
            'Gunakan nomor aktif yang dapat Anda akses',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textGrayField,
            ),
          ),
          const SizedBox(height: 10),
          PhoneFormField(
            textEditingController: _phoneController,
            enabled: !isLoading,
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
                  onChanged: isLoading
                      ? null
                      : (value) async {
                          if (_acceptedTerms == true) {
                            setState(() => _acceptedTerms = false);
                            return;
                          }

                          final result = await context.push<bool?>(
                            '/tos?return_agreement=true',
                          );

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
                        color: AppColors.zinc600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.zinc600,
                        ),
                        children: [
                          TextSpan(
                            text: 'Dengan menyetujui opsi ini, Anda membaca dan menyetujui ',
                          ),
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isLoading
                                  ? AppColors.textGrayField
                                  : AppColors.zinc600,
                              decoration: TextDecoration.underline,
                              decorationColor: isLoading
                                  ? AppColors.textGrayField
                                  : AppColors.zinc600,
                            ),
                            recognizer: isLoading ? null : _termsRecognizer,
                          ),
                          TextSpan(text: ' serta '),
                          TextSpan(
                            text: 'Kebijakan Privasi',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isLoading
                                  ? AppColors.textGrayField
                                  : AppColors.zinc600,
                              decoration: TextDecoration.underline,
                              decorationColor: isLoading
                                  ? AppColors.textGrayField
                                  : AppColors.zinc600,
                            ),
                            recognizer: isLoading ? null : _termsRecognizer,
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
              onPressed: (_acceptedTerms && !isLoading) ? _handleSubmit : null,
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
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
