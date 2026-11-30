# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**SIMAS Mobile** - A Flutter mobile application (Dart `^3.13.1`) using Clean Architecture with feature-based organization. Features: `auth`, `kyc`.

## Common Commands

```bash
flutter run --dart-define=baseUrl=<api-url>   # all defines: see Environment Variables
flutter analyze --fatal-infos                 # run before finishing; infos count as errors
flutter test test/path/to_test.dart           # single test file
```

More commands (build, pub): `docs/commands.md`. There is no code generation (no `build_runner`).

## Architecture

Layout: `lib/app/` (bootstrap, config, providers, router, theme) · `lib/core/` (enums, errors, network, storage, utils, widgets) · `lib/features/<name>/{business,data,presentation}`. Full tree and new-feature checklist: `docs/architecture.md`.

- **Rule:** Dependencies only flow inward. Never from Data to Business or Business to Presentation.
- Every feature MUST have `[feature]_remote_datasource.dart` (throws `ServerException`)
  and `[feature]_local_datasource.dart` (throws `CacheException`).
- Repository impls take both datasources, catch exceptions, and return `Either<Failure, T>`.
- Providers (datasource → repository → usecase) live in `presentation/providers/` (`[feature]_provider_dependencies.dart`).

## Error Handling

- All repositories & usecases return `Either<Failure, T>` (fpdart); providers use `.fold()`.
- Failure types, exceptions and caching rules: `docs/error-handling.md`.

## State, UI & Conventions

- Riverpod 3.x `Notifier`; state classes extend `Equatable` + `copyWith`.
- `ref.watch` for UI, `ref.listen` for side effects (navigation, snackbars);
  form widgets extend `ConsumerStatefulWidget`.
- UI imports `package:material_ui/material_ui.dart`; do not import `package:flutter/material.dart`.
- Always call `ScaffoldMessenger.of(context).hideCurrentSnackBar()` before `showSnackBar` (don't use `key`).
- `abstract final class` for singletons/utilities; entities extend `Equatable`.
- Colors via `AppColors` (`lib/app/theme/app_colors.dart`); font family **Inter** (`AppTheme`).
- Storage: `SecureStorage` for tokens/sensitive data, `LocalStorage` for preferences.

## Language & Locale

- This app is used in **Indonesia**. All user-facing text MUST be in Indonesian (Bahasa Indonesia): UI labels, buttons, error messages, snackbars, validation messages, and any `Failure.message` shown to users. Example: `'Login gagal. Silakan coba lagi.'`
- Code identifiers, comments, and docs stay in English.

## Package Usage Policy

**Do NOT use any package outside those already installed in `pubspec.yaml`.**
Need a new package? Don't install it: submit the name, version, and reason, then wait for approval.
Installed packages and versions: `docs/dependencies.md`.

## Environment Variables

Passed with `--dart-define=<name>=<value>` and read in `lib/app/config/app_config.dart`. A define you omit silently becomes an empty string.

- `baseUrl`: main API (required for API calls)
- `googleServerClientId`: Google Sign-In
- `ocrBaseUrl`: KTP OCR service
- `wilayahBaseUrl`: province/regency/district/village lookup

## Detailed guides (read when relevant; not auto-imported)

| When working on… | Read |
|---|---|
| New features, layers, naming, DI, entity vs model, project layout | `docs/architecture.md` |
| Repository, usecase, Failure, caching | `docs/error-handling.md` |
| State, routing, networking, storage, bootstrap, theme, form, snackbar | `docs/app-infrastructure.md` |
| Login, register/OTP, Google login, token refresh, offline mode | `docs/auth-flow.md` |
| KYC flow (scan KTP → form → face → verification) | `docs/kyc-flow.md` |
| Build/test/pub commands, dart-define details | `docs/commands.md` |
| Google Sign-In | `docs/packages/google-sign-in.md` |
| Scanning KTP / camera | `docs/packages/camerawesome.md` |
| KYC face verification | `docs/packages/face-detection-tflite.md` |
| Image processing, path_provider | `docs/packages/image-and-path-provider.md` |
| Dependency versions, SDK, platform | `docs/dependencies.md` |
