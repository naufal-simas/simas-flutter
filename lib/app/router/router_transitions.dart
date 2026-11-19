import 'package:material_ui/material_ui.dart';

/// Slide dari kanan.
Widget slideFromRight(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final slide = Tween<Offset>(
    begin: const Offset(1.0, 0.0),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return SlideTransition(
    position: slide,
    child: child,
  );
}

/// Slide dari kiri.
Widget slideFromLeft(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final slide = Tween<Offset>(
    begin: const Offset(-1.0, 0.0),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return SlideTransition(
    position: slide,
    child: child,
  );
}

/// Slide dari bawah.
Widget slideFromBottom(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final slide = Tween<Offset>(
    begin: const Offset(0.0, 1.0),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return SlideTransition(
    position: slide,
    child: child,
  );
}

/// Slide dari atas.
Widget slideFromTop(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final slide = Tween<Offset>(
    begin: const Offset(0.0, -1.0),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return SlideTransition(
    position: slide,
    child: child,
  );
}

/// Fade.
Widget fade(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  return FadeTransition(
    opacity: curvedAnimation,
    child: child,
  );
}

/// Fade + slide dari kanan.
Widget fadeSlideFromRight(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final slide = Tween<Offset>(
    begin: const Offset(0.15, 0.0),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return FadeTransition(
    opacity: curvedAnimation,
    child: SlideTransition(
      position: slide,
      child: child,
    ),
  );
}

/// Fade + slide dari bawah.
Widget fadeSlideFromBottom(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final slide = Tween<Offset>(
    begin: const Offset(0.0, 0.15),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return FadeTransition(
    opacity: curvedAnimation,
    child: SlideTransition(
      position: slide,
      child: child,
    ),
  );
}

/// Scale + fade.
Widget scale(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final scale = Tween<double>(
    begin: 0.95,
    end: 1.0,
  ).animate(curvedAnimation);

  return FadeTransition(
    opacity: curvedAnimation,
    child: ScaleTransition(
      scale: scale,
      child: child,
    ),
  );
}

/// Scale dari sedikit besar ke ukuran normal + fade.
Widget scaleDown(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final scale = Tween<double>(
    begin: 1.05,
    end: 1.0,
  ).animate(curvedAnimation);

  return FadeTransition(
    opacity: curvedAnimation,
    child: ScaleTransition(
      scale: scale,
      child: child,
    ),
  );
}

/// Rotasi + fade.
Widget rotation(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final rotation = Tween<double>(
    begin: -0.05,
    end: 0.0,
  ).animate(curvedAnimation);

  return FadeTransition(
    opacity: curvedAnimation,
    child: RotationTransition(
      turns: rotation,
      child: child,
    ),
  );
}

/// Scale + fade + slide dari bawah.
Widget scaleFadeSlideFromBottom(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curvedAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  final scale = Tween<double>(
    begin: 0.95,
    end: 1.0,
  ).animate(curvedAnimation);

  final slide = Tween<Offset>(
    begin: const Offset(0.0, 0.08),
    end: Offset.zero,
  ).animate(curvedAnimation);

  return FadeTransition(
    opacity: curvedAnimation,
    child: SlideTransition(
      position: slide,
      child: ScaleTransition(
        scale: scale,
        child: child,
      ),
    ),
  );
}
