# AGENTS.md — SIMAS Mobile

Compact guide for OpenCode (and other agents) working in this Flutter repo.

## Quick commands

```bash
flutter pub get
flutter analyze            # lint + static analysis
flutter test               # currently problematic (see Testing gotchas)
flutter run -d <device_id> --dart-define-from-file=config.development.json
flutter build apk --release --dart-define-from-file=config.production.json
```

Run order: `flutter pub get` → `flutter analyze` → `flutter test` → build/run.

## Environment configuration (source of truth)

Environment values are compiled via `--dart-define` / `--dart-define-from-file`:

- **Dev / debug**: `config.development.json`
- **Profile / staging**: `config.staging.json`
- **Release / production**: `config.production.json`

Required keys (read with `String.fromEnvironment` in `lib/app/config/app_config.dart`):

- `baseUrl`
- `googleServerClientId`
- `ocrBaseUrl`
- `wilayahBaseUrl`

`config.template.json` holds empty placeholders. **Do not commit real config files**: `.gitignore` ignores `/config.*.json` except `config.template.json`.

VS Code launch configs already wire the right files for debug/profile/release (`.vscode/launch.json`).

## Project structure

Flutter app using **Clean Architecture** + **feature folders** + **Riverpod**:

```
lib/
├── main.dart
├── app/                # Theme, routing, AppConfig
├── core/               # Shared utilities
│   ├── errors/         # Failure/Exception hierarchy
│   ├── network/        # Dio clients, interceptors, network info
│   ├── storage/        # SecureStorage (sensitive), LocalStorage (prefs)
│   ├── utils/          # Helpers
│   └── widgets/        # Shared UI pieces
└── features/
    └── <feature_name>/
        ├── business/   # Entities, repository interfaces, use cases
        ├── data/       # Data sources, models, repository implementations
        └── presentation/
            ├── pages/
            ├── providers/
            └── widgets/
```

Entry points:

- `lib/main.dart` — app bootstrap with `ProviderScope` and `routerProvider`.
- `lib/app/router/app_router.dart` — all routes defined here; route redirects live here too.
- `lib/app/config/app_config.dart` — compile-time env constants.

## Key conventions

- **Layer naming**:
  - `business/entities/` → singular (`user_entity.dart`)
  - `business/repositories/` → singular interface (`user_repository.dart`)
  - `business/usecases/` → plural actions (`login_usecase.dart`)
  - `data/datasources/` → plural (`*_remote_datasource.dart`, `*_local_datasource.dart`)
  - `data/models/` → singular (`user_model.dart`)
  - `data/repositories/` → singular implementation (`user_repository_impl.dart`)
  - `presentation/pages/` → singular (`login_page.dart`)
  - `presentation/providers/` → plural (`auth_providers.dart`)
- **Feature folders** use kebab-case (`user_profile`, `kyc`).
- **Error handling** uses `fpdart` `Either<Failure, T>`.
  - Repositories return `Either`.
  - Use `.fold()` in providers/notifiers.
- **Caching is blocking** for auth operations — `AuthRepositoryImpl` fails login/verify/get-current-user if local token/user caching fails.
- **SnackBars**: call `ScaffoldMessenger.of(context).hideCurrentSnackBar()` before showing a new one to avoid stacking.

See `CLAUDE.md` for the full style guide (Indonesian), including exact `camerawesome` and `google_sign_in` patterns.

## Native plugin / build quirks

- `face_detection_tflite` pulls `dartcv4`, which requires **CMake on the build host**. You may see native-asset build failures if CMake is not on `PATH`.
- `camerawesome` expects custom UI via `CameraAwesomeBuilder.awesome` slot builders (`topActionsBuilder`, `bottomActionsBuilder`, etc.), not the default `awesome()` controls. Permission rejection must be re-handled by re-creating the builder with a `KeyedSubtree` upgrade.
- `google_sign_in: 7.2.0` uses a changed API in this app:
  - Use `GoogleSignIn.instance`
  - Call `.initialize(serverClientId: ...)` once first
  - Trigger sign-in with `.authenticate()` (not `.signIn()`)
  - Get token from `account.authentication.idToken` (no `accessToken`)
- **Camera permissions are not currently declared** in `AndroidManifest.xml` or `ios/Runner/Info.plist`, even though `CLAUDE.md` says they are required. Verify/fix before running camera flows on a real device.

## Analysis & testing

- Lint rules are `package:flutter_lints/flutter.yaml` plus `riverpod_lint` (`analysis_options.yaml`).
- `flutter test` currently fails because:
  1. `test/widget_test.dart` is the default counter-app smoke test and no longer matches the app UI.
  2. Native asset compilation for `dartcv4` (transitive via `face_detection_tflite`) fails without CMake.

## Assets & fonts

- Asset dirs: `assets/icons/`, `assets/images/`
- Font family: `Plus Jakarta Sans` (multiple weights in `assets/fonts/Plus Jakarta Sans/`)

## A note on CLAUDE.md

`CLAUDE.md` exists and is more verbose. Keep it for deep reference; this file only highlights the must-know command-line and structural gotchas an agent is likely to miss.