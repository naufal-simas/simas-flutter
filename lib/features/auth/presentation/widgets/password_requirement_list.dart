import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

const int _minLength = 8;
const int _maxLength = 32;
const String _specialCharExamples = r'!@#$%&*';

final RegExp _lowercase = RegExp(r'[a-z]');
final RegExp _uppercase = RegExp(r'[A-Z]');
final RegExp _digit = RegExp(r'[0-9]');

/// Any character that is not a letter, digit or whitespace. Deliberately not
/// limited to [_specialCharExamples], which is only shown as a hint.
final RegExp _specialChar = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);

/// Rules a registration password must satisfy.
///
/// Shared by [PasswordRequirementList] and the form validator
/// ([PasswordRequirement.validate]) so the checklist and validation can
/// never disagree.
enum PasswordRequirement {
  minLength('Minimal $_minLength karakter'),
  lowercase('Huruf kecil'),
  uppercase('Huruf besar'),
  number('Angka'),
  specialChar('Karakter khusus (Contoh: $_specialCharExamples)');

  const PasswordRequirement(this.label);

  /// User-facing (Indonesian) description shown in the checklist.
  final String label;

  bool isMet(String password) => switch (this) {
    minLength => password.length >= _minLength,
    lowercase => _lowercase.hasMatch(password),
    uppercase => _uppercase.hasMatch(password),
    number => _digit.hasMatch(password),
    specialChar => _specialChar.hasMatch(password),
  };

  /// `TextFormField` validator: fails while any requirement is unmet.
  ///
  /// Empty input is left to the `required` validator.
  static String? validate(String? value) {
    final password = value ?? '';
    if (password.length > _maxLength) {
      return 'Kata sandi maksimal $_maxLength karakter';
    }
    if (values.any((requirement) => !requirement.isMet(password))) {
      return 'Kata sandi belum memenuhi persyaratan';
    }
    return null;
  }
}

/// Live checklist of [PasswordRequirement]s for the given [password].
///
/// Neutral while [password] is empty and the field is untouched; afterwards
/// each rule turns green (met) or red (unmet).
class PasswordRequirementList extends StatelessWidget {
  const PasswordRequirementList({
    super.key,
    required this.password,
    this.touched = false,
  });

  final String password;

  /// Whether the user has already interacted with the field or tried to
  /// submit, so an empty [password] is shown as unmet instead of neutral.
  final bool touched;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400);
    final pristine = password.isEmpty && !touched;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final requirement in PasswordRequirement.values)
          _RequirementRow(
            label: requirement.label,
            met: requirement.isMet(password),
            pristine: pristine,
            style: style,
          ),
      ],
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.label,
    required this.met,
    required this.pristine,
    required this.style,
  });

  final String label;
  final bool met;
  final bool pristine;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = pristine
        ? AppColors.textGrayField
        : met
        ? AppColors.green600
        : AppColors.errorMain;

    return Semantics(
      label: '$label, ${met ? 'terpenuhi' : 'belum terpenuhi'}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 12,
            height: 16,
            child: Icon(
              met ? Icons.check : Icons.circle_outlined,
              size: 12,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(label, style: style?.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
