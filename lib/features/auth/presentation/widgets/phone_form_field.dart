import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  /// Height of the field's input box under the current theme; the prefix
  /// fills it so the gray segment meets the outline.
  static const double _fieldHeight = 56;

  /// Resolves the outline color the decorator draws for the current state,
  /// using the same border precedence as [InputDecorator].
  static WidgetStateColor _outlineColor(ThemeData theme) {
    final inputTheme = theme.inputDecorationTheme;
    return WidgetStateColor.resolveWith((states) {
      final hasError = states.contains(WidgetState.error);
      final InputBorder? border;
      if (states.contains(WidgetState.disabled)) {
        border = hasError ? inputTheme.errorBorder : inputTheme.disabledBorder;
      } else if (states.contains(WidgetState.focused)) {
        border = hasError
            ? inputTheme.focusedErrorBorder
            : inputTheme.focusedBorder;
      } else {
        border = hasError ? inputTheme.errorBorder : inputTheme.enabledBorder;
      }
      if (border != null) return border.borderSide.color;
      // Material 3 default outline when the theme defines no border here.
      return states.contains(WidgetState.disabled)
          ? theme.colorScheme.onSurface.withValues(alpha: 0.12)
          : theme.colorScheme.outline;
    });
  }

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
        prefixIconColor: _outlineColor(theme),
        // Inset by the 1px outline so focus/error border colors stay visible;
        // the right margin plus the decorator's 4px gap makes an 8px gap to the input.
        prefixIcon: Container(
          height: _fieldHeight - 2,
          margin: const EdgeInsets.only(left: 1, right: 4),
          padding: const EdgeInsets.only(left: 8),
          decoration: const BoxDecoration(
            color: AppColors.zinc200,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(11)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/icons/flag-indonesia.svg',
                width: 16,
                height: 16,
              ),
              const SizedBox(width: 7),
              Text(
                '+62',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 8),
              // Divider between the country code and the number input. Its
              // color comes from prefixIconColor, which the decorator
              // resolves against the field's state and exposes via IconTheme.
              Builder(
                builder: (context) =>
                    Container(width: 1, color: IconTheme.of(context).color),
              ),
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
