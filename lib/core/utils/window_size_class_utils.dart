import 'package:simas_mobile/core/enums/screen_size_type.dart';

ScreenSizeType getScreenSizeType(double width) {
  if (width < 600) {
    return ScreenSizeType.compact;
  }

  if (width < 840) {
    return ScreenSizeType.medium;
  }

  if (width < 1200) {
    return ScreenSizeType.expanded;
  }

  if (width < 1600) {
    return ScreenSizeType.large;
  }

  return ScreenSizeType.extraLarge;
}
