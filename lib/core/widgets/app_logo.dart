import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';

class AppLogo extends StatelessWidget {
  const new({super.key, this.height = 25});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset('assets/icons/icon-text.svg', height: height);
  }
}
