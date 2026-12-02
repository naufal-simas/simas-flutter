import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

/// One choice shown in a [SelectBottomSheetField]: [value] is what the form
/// stores, [label] is what the user sees.
class SelectOption extends Equatable {
  const SelectOption({required this.value, required this.label});

  final String value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}

/// A form field that looks like a text input and opens a bottom sheet of
/// [options] to pick from, replacing a [DropdownButtonFormField].
///
/// [value] is owned by the parent: when it changes from outside (for example
/// OCR auto-fill or a cascading reset), the field follows it.
class SelectBottomSheetField extends FormField<String> {
  SelectBottomSheetField({
    super.key,
    required this.title,
    required this.options,
    required this.hintText,
    this.value,
    this.onChanged,
    super.validator,
    super.enabled = true,
  }) : super(
         initialValue: value,
         builder: (field) {
           final selectedLabel = options
               .where((option) => option.value == field.value)
               .firstOrNull
               ?.label;

           Future<void> openSheet() async {
             final picked = await showSelectBottomSheet(
               context: field.context,
               title: title,
               options: options,
               selectedValue: field.value,
             );
             if (picked == null || picked == field.value) return;
             field.didChange(picked);
             // Clear a submit-time "required" error as soon as a value is chosen.
             if (field.hasError) field.validate();
             onChanged?.call(picked);
           }

           return InkWell(
             onTap: field.widget.enabled ? openSheet : null,
             borderRadius: const BorderRadius.all(Radius.circular(12)),
             child: InputDecorator(
               isEmpty: selectedLabel == null,
               decoration: InputDecoration(
                 hintText: hintText,
                 errorText: field.errorText,
                 enabled: field.widget.enabled,
                 suffixIcon: const Icon(
                   Icons.keyboard_arrow_down,
                   color: AppColors.textGray,
                 ),
               ),
               child: Text(
                 selectedLabel ?? '',
                 maxLines: 1,
                 overflow: TextOverflow.ellipsis,
               ),
             ),
           );
         },
       );

  /// Sheet header, e.g. `'Agama'`.
  final String title;

  /// Choices listed in the sheet, in display order.
  final List<SelectOption> options;

  /// Placeholder shown while nothing is selected.
  final String hintText;

  /// Currently selected [SelectOption.value], or null for none.
  final String? value;

  /// Called with the new value when the user picks a different option.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _SelectBottomSheetFieldState();
}

class _SelectBottomSheetFieldState extends FormFieldState<String> {
  @override
  SelectBottomSheetField get widget => super.widget as SelectBottomSheetField;

  @override
  void didUpdateWidget(covariant SelectBottomSheetField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) setValue(widget.value);
  }
}

/// Shows the option picker sheet and resolves to the picked value, or null
/// when it is dismissed.
Future<String?> showSelectBottomSheet({
  required BuildContext context,
  required String title,
  required List<SelectOption> options,
  String? selectedValue,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.light,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.75,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (_) => _SelectBottomSheet(
      title: title,
      options: options,
      selectedValue: selectedValue,
    ),
  );
}

class _SelectBottomSheet extends StatelessWidget {
  const _SelectBottomSheet({
    required this.title,
    required this.options,
    required this.selectedValue,
  });

  final String title;
  final List<SelectOption> options;
  final String? selectedValue;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.zinc200,
                borderRadius: BorderRadius.all(Radius.circular(32)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 20 / 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.zinc900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Semantics(
                    button: true,
                    label: 'Tutup',
                    child: InkResponse(
                      onTap: () => Navigator.of(context).pop(),
                      radius: 22,
                      child: Icon(
                        Icons.cancel_outlined,
                        color: AppColors.zinc600,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (options.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Belum ada pilihan tersedia',
                  style: TextStyle(fontSize: 14, color: AppColors.textGray),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    return _OptionTile(
                      label: option.label,
                      selected: option.value == selectedValue,
                      showDivider: index < options.length - 1,
                      onTap: () => Navigator.of(context).pop(option.value),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.showDivider,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? AppColors.cardBlue : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.all(8),
            alignment: Alignment.centerLeft,
            decoration: showDivider
                ? const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.zinc200),
                    ),
                  )
                : null,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                height: 20 / 16,
                color: AppColors.zinc900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
