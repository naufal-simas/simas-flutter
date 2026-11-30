# Commands

```bash
# Development
flutter run --dart-define=baseUrl=<api-url>    # Run the app (see Dart defines below)
flutter run -d <device_id>                     # Run on specific device
flutter analyze                                # Run static analysis
flutter analyze --fatal-infos                  # Treat info-level issues as errors
flutter test                                   # Run all tests
flutter test test/path/to_test.dart            # Run single test file
flutter test --plain-name "test name"          # Run tests matching name

# Build
flutter build apk --debug                      # Debug APK
flutter build apk --release                    # Release APK
flutter build ios --simulator --no-codesign    # iOS simulator build

# Dependencies
flutter pub get                                # Get dependencies
flutter pub add <package>                      # Needs approval first (see CLAUDE.md package policy)
flutter pub upgrade                            # Upgrade dependencies
```

## Dart defines

Read in `lib/app/config/app_config.dart` with `String.fromEnvironment`. A define you do not pass becomes an empty string, with no error.

| Define | Used by |
|---|---|
| `baseUrl` | `AuthenticatedClient` and `UnauthenticatedClient` (`lib/core/network/api_client.dart`) |
| `googleServerClientId` | `GoogleSignIn.initialize()` in `login_page.dart` |
| `ocrBaseUrl` | KTP OCR (`KycRemoteDataSourceImpl`, `/api/extract-ktp`) |
| `wilayahBaseUrl` | Province, regency, district and village lookup (`KycRemoteDataSourceImpl`) |

```bash
flutter run \
  --dart-define=baseUrl=<api-url> \
  --dart-define=googleServerClientId=<client-id> \
  --dart-define=ocrBaseUrl=<ocr-url> \
  --dart-define=wilayahBaseUrl=<wilayah-url>
```

## Code generation

None. `build_runner` is not a dependency and `lib/` has no generated files, so there is no code generation step.
