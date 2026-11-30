# App Infrastructure Details

## App Bootstrap

`main()` awaits `AppBootstrap.initialize()` (`lib/app/bootstrap/app_bootstrap.dart`) before `runApp(ProviderScope(child: MyApp()))`. It runs `WidgetsFlutterBinding.ensureInitialized()`, then `KeychainCleaner.clearIfFirstLaunch()` through a temporary `ProviderContainer` (`keychainCleanerProvider` in `lib/app/providers/app_providers.dart`).

- iOS only: on the first launch after an install it runs `SecureStorage.clearAll()`, because the Keychain survives an uninstall. The first-launch flag is `StorageKeys.isFirstAppLaunch` in `LocalStorage`.
- This must finish before `AuthSessionNotifier` reads tokens from storage.
- It never throws. A cleanup failure must not block startup.

## State Management

Uses **Riverpod 3.x** with the `Notifier` pattern:
- `Notifier` extends `Notifier<T>` for state management, exposed with `NotifierProvider`
- `Provider` for dependency injection
- State classes extend `Equatable` for proper comparison
- Async operations handle `Either` results with `.fold()`
- Notifiers: `AuthSessionNotifier`, `LoginFormNotifier`, `RegisterFormNotifier`, `OtpFormNotifier`, `LoginSsoFormNotifier`, `KycSessionNotifier`

### State Pattern with Equatable

```dart
import 'package:equatable/equatable.dart';

class AuthSessionState extends Equatable {
  final UserEntity? user;
  final AuthTokenEntity? tokens;
  final bool isLoading;
  final bool isInitialized;

  const AuthSessionState({
    this.user,
    this.tokens,
    this.isLoading = false,
    this.isInitialized = false,
  });

  bool get isAuthenticated => tokens != null && tokens!.isValid;

  AuthSessionState copyWith({...}) { ... }

  @override
  List<Object?> get props => [user, tokens, isLoading, isInitialized];
}
```

## UI & Theme

- Import `package:material_ui/material_ui.dart`. No file in `lib/` imports `package:flutter/material.dart`.
- `AppTheme.lightTheme` (`lib/app/theme/app_theme.dart`) sets the font family **Inter** and the input decoration theme. Colors are in `AppColors` (`lib/app/theme/app_colors.dart`).
- Screen size classes: `getScreenSizeType(width)` in `lib/core/utils/window_size_class_utils.dart` returns a `ScreenSizeType` (`compact` < 600, `medium` < 840, `expanded` < 1200, `large` < 1600, otherwise `extraLarge`).

## Routing

**go_router**, configured in `lib/app/router/app_router.dart`:
- `routerProvider` (`Provider<GoRouter>`) starts at `/splash`. `RouterNotifier` listens to `authSessionProvider` and is the router's `refreshListenable`.
- The global `redirect` handles the splash gate, auth pages and KYC pages. Rules: `docs/auth-flow.md` (Routing after auth) and `docs/kyc-flow.md`.
- Every route is a `CustomTransitionPage` whose `transitionsBuilder` comes from `lib/app/router/router_transitions.dart`: `fade`, `slideFromRight`, `slideFromLeft`, `slideFromBottom`, `slideFromTop`, `fadeSlideFromRight`, `fadeSlideFromBottom`, `scale`, `scaleDown`, `rotation`, `scaleFadeSlideFromBottom`.
- Route data: `/tos` reads the `return_agreement` query parameter. `/register-sso` reads `extra` (`name`, `email`, `tempUserId`).

## Networking

Two Dio clients based on authentication requirement (`lib/core/network/api_client.dart`). Both are `abstract final class` singletons: use `AuthenticatedClient.instance` or `UnauthenticatedClient.instance` (a `Dio`). Both use the base URL `AppConfig.baseUrl` (from `--dart-define=baseUrl=...`), 30s connect and receive timeouts, JSON headers, and a `LogInterceptor` that prints bodies with the prefix `[API]`.

**UnauthenticatedClient**:
- For requests that do NOT require authentication (login, register, OTP, OAuth, refresh token)
- Uses only `LogInterceptor` (no token refresh)
- Used directly in datasources for auth endpoints
- The KYC datasource also uses it for the OCR and wilayah services, passing absolute URLs built from `AppConfig.ocrBaseUrl` and `AppConfig.wilayahBaseUrl`

**AuthenticatedClient**:
- For requests that require authentication
- Adds `TokenRefreshInterceptor` for automatic token refresh (see `docs/auth-flow.md`)

Error handling via `failureFromDioException` in `lib/core/errors/failures.dart`.

`NetworkInfo` (`lib/core/network/network_info.dart`, `internet_connection_checker_plus`) offers `isConnected`, `status` and `onStatusChange` as static members.

## Storage

Two storage layers. Both are `abstract final class` static utilities with typed helpers (`setString`/`getString`, `setInt`/`getInt`, `setBool`/`getBool`, `setMap`/`getMap`, `containsKey`, `remove`, `clearAll`). `LocalStorage` also has `setDouble`, `setStringList`, `setListMap` and `getAllKeys`.

1. **SecureStorage** (`flutter_secure_storage`) - Tokens, sensitive user data, KYC data
   - Keys are string constants in `SecureStorageKeys` (an `abstract final class`, not an enum)
   - **Data stored as structured objects** (JSON through `setMap`)
2. **LocalStorage** (`shared_preferences`, using `SharedPreferencesAsync`) - App preferences, non-sensitive data
   - Keys are string constants in `StorageKeys`

### Storage Keys

```dart
abstract final class SecureStorageKeys {
  static const String authTokens = 'auth_tokens';   // AuthTokenEntity as JSON
  static const String userData = 'user_data';       // UserModel as JSON
  static const String ktpImage = 'ktp_image';       // KtpImageModel (KTP image path)
  static const String kycFormData = 'kyc_form_data'; // KtpFormModel (form data)
  static const String kycFace = 'kyc_face';         // KYC face image path
}

abstract final class StorageKeys {
  static const String isFirstAppLaunch = 'is_first_app_launch';
}
```

## Form Validation

Uses **form_builder_validators** with `FormBuilderValidators.compose()` for complex validation chains.

## SnackBar Usage

Use `ScaffoldMessenger` with `hideCurrentSnackBar()` to prevent SnackBars from stacking when showing repeated error messages:

```dart
// ✅ CORRECT - Hide the current SnackBar before showing a new one
ref.listen<LoginFormState>(loginFormProvider, (previous, next) {
  if (next.error != null && previous?.error != next.error) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(next.error!),
        backgroundColor: Colors.red,
      ),
    );
    ref.read(loginFormProvider.notifier).clearError();
  }
});

// ❌ WRONG - SnackBars can stack up if called repeatedly
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(errorMessage)),
);
```

**Note:** Don't use `key` on a SnackBar for deduplication — the `hideCurrentSnackBar()` approach is more reliable.
