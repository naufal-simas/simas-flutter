import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

class LoadingScreen extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingScreen({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,

        if (isLoading)
          Positioned.fill(
            child: AbsorbPointer(
              absorbing: true,
              child: Container(
                color: Colors.black54,
                child: const Center(child: CircularProgressIndicator(
                  color: AppColors.primary,
                )),
              ),
            ),
          ),
      ],
    );
  }
}
