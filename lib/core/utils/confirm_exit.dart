import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

Future<bool> confirmExit(
  BuildContext context, {
  required String title,
  required String content,
  required cancelButtonValue,
  required okButtonValue,
  bool barrierDismissible = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) {
      return AlertDialog.adaptive(
        title: Text(title),
        content: Text(content),
        actions: [
          OutlinedButton(
            onPressed: () => dialogContext.pop(false),
            child: Text(cancelButtonValue),
          ),
          FilledButton(
            onPressed: () => dialogContext.pop(true),
            child: Text(okButtonValue),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
