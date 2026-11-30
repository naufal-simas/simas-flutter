# Dependencies

Source of truth: `pubspec.yaml` (constraint) and `pubspec.lock` (resolved version). Update this table whenever either changes.

## Platform

- Dart SDK `^3.13.1`
- iOS deployment target 15.0 (Xcode project, and `hooks.user_defines.dartcv4.ios.deployment_target` in `pubspec.yaml`)

## Packages

| Package | pubspec | Locked | Usage |
|---|---|---|---|
| `material_ui` | ^1.11.1 | 1.11.1 | Material Design components and theming. Imported as `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart` |
| `flutter_riverpod` | ^3.4.3 | 3.4.3 | State management |
| `go_router` | ^18.1.2 | 18.1.4 | Declarative routing |
| `dio` | ^5.11.1 | 5.11.1 | HTTP client for API calls |
| `flutter_secure_storage` | ^11.2.0 | 11.2.0 | Secure storage for tokens |
| `shared_preferences` | ^2.5.6 | 2.5.6 | Local preferences storage |
| `form_builder_validators` | ^11.3.0 | 11.3.0 | Form validation |
| `internet_connection_checker_plus` | ^3.1.2 | 3.1.2 | Network connectivity check |
| `flutter_svg` | ^2.3.2 | 2.4.0 | SVG rendering |
| `carousel_slider` | ^5.1.2 | 5.1.2 | Image carousel widget |
| `cupertino_icons` | ^2.0.0 | 2.0.0 | iOS-style icons |
| `fpdart` | ^1.2.0 | 1.2.0 | Functional programming (Either) |
| `equatable` | ^3.0.0 | 3.0.0 | Value equality |
| `pinput` | ^7.0.0 | 7.0.0 | PIN input widget |
| `google_sign_in` | ^7.2.0 | 7.2.0 | Google authentication |
| `camerawesome` | ^2.5.0 | 2.5.0 | Camera access for KYC document capture |
| `image` | ^4.12.0 | 4.13.1 | Image processing/manipulation |
| `path_provider` | ^2.1.6 | 2.1.6 | Access to device directories for file storage |
| `face_detection_tflite` | ^6.10.1 | 6.10.1 | Real-time face detection & facial landmarks (LiteRT/TFLite) |
| `image_picker` | ^1.2.4 | 1.2.4 | Declared in `pubspec.yaml`, but currently not imported anywhere in `lib/` |

Dev dependencies: `flutter_test` (SDK), `flutter_lints` ^6.0.0 (locked 6.0.0).

There is no code generation: `build_runner` is not a dependency.
