import 'package:material_ui/material_ui.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/utils/phone_number_utils.dart';

class PhoneFormField extends StatelessWidget {
  const PhoneFormField({
    super.key,
    required this._textEditingController,
    this._autovalidateMode,
    this._enabled = true,
  });

  final TextEditingController _textEditingController;
  final AutovalidateMode? _autovalidateMode;
  final bool _enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: _textEditingController,
      enabled: _enabled,
      keyboardType: TextInputType.phone,
      autovalidateMode: _autovalidateMode,
      inputFormatters: [PhoneNumberFormatter()],
      decoration: InputDecoration(
        hintText: '812-3456-7890',
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        prefixIcon: Container(
          padding: const EdgeInsets.only(left: 12, right: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.buttonGrayBorder,
                    width: 1,
                  ),
                ),
                child: ClipOval(
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(color: const Color(0xFFCE1126)),
                      ),
                      Expanded(child: Container(color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '+62',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 10),
              Container(height: 20, width: 1, color: AppColors.lineGray),
            ],
          ),
        ),
      ),
      validator: FormBuilderValidators.compose([
        FormBuilderValidators.required(errorText: 'Nomor telepon wajib diisi'),
        FormBuilderValidators.phoneNumber(
          regex: indonesiaPhoneNumberRegex,
          errorText: 'Masukkan nomor telepon yang valid',
        ),
      ]),
    );
  }
}
