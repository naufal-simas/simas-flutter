# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**SIMAS Mobile** - A Flutter mobile application using Clean Architecture with feature-based organization.

## Common Commands

```bash
# Development
flutter run                                    # Run the app
flutter run -d <device_id>                     # Run on specific device
flutter analyze                                # Run static analysis
flutter analyze --fatal-infos                 # Treat info-level issues as errors
flutter test                                   # Run all tests
flutter test test/path/to_test.dart            # Run single test file
flutter test --plain-name "test name"          # Run tests matching name

# Build
flutter build apk --debug                      # Debug APK
flutter build apk --release                    # Release APK
flutter build ios --simulator --no-codesign   # iOS simulator build

# Dependencies
flutter pub get                                # Get dependencies
flutter pub add <package>                      # Add a dependency
flutter pub upgrade                            # Upgrade dependencies

# Code Generation
flutter pub run build_runner build             # Run build_runner for code gen
flutter pub run build_runner watch             # Watch mode for code gen
```

## Architecture

### Clean Architecture Structure

```
lib/
├── app/                    # App-level configuration
│   ├── config/            # AppConfig (baseUrl from env)
│   ├── router/            # go_router configuration
│   │   └── app_router.dart
│   └── theme/             # ThemeData, AppColors
├── core/                  # Shared utilities (cross-feature)
│   ├── errors/            # Failure types, exceptions
│   │   ├── exceptions.dart # AppException hierarchy (Data Layer)
│   │   └── failures.dart  # Failure hierarchy + Dio converter
│   ├── network/           # ApiClient, interceptors
│   ├── storage/           # SecureStorage, LocalStorage
│   ├── utils/            # Utility classes
│   └── widgets/          # Shared widgets (AppLogo)
└── features/              # Feature modules
    └── [feature_name]/
        ├── business/      # Domain layer
        │   ├── entities/  # Pure entities (extends Equatable)
        │   ├── repositories/ # Repository interfaces (returns Either)
        │   └── usecases/ # Business logic (returns Either)
        ├── data/          # Data layer
        │   ├── datasources/
        │   │   ├── [feature]_remote_datasource.dart   # Remote API
        │   │   └── [feature]_local_datasource.dart    # Local Storage
        │   ├── models/    # JSON-serializable models (extends entities)
        │   └── repositories/ # Repository implementations (catch → Either)
        └── presentation/  # UI layer
            ├── pages/     # Full-page widgets
            ├── providers/ # Riverpod providers/notifiers (use .fold())
            └── widgets/   # Reusable UI components
```

### DataSources Pattern

**SETIAP feature WAJIB memiliki datasources, baik remote maupun local:**

```
data/
└── datasources/
    ├── [feature]_remote_datasource.dart   # API calls (online)
    └── [feature]_local_datasource.dart     # Storage access (offline)
```

#### Remote DataSource
- Meng-handle semua API calls
- Throw typed `ServerException` saat error
- Menggunakan Dio untuk HTTP requests

#### Local DataSource
- Meng-handle semua storage operations
- Throw typed `CacheException` saat error
- Menggunakan SecureStorage untuk data sensitif
- Menggunakan LocalStorage untuk preferences

### Feature Folder Naming Convention

- Gunakan **kebab-case**: `user_profile`, `notifications`, `attendance`
- Nama folder **plural** untuk collections: `users`, `products`
- Nama folder **singular** untuk concepts: `auth`, `profile`

### Layer Naming Convention

```
business/
├── entities/          # Singular: user_entity.dart
├── repositories/      # Singular: user_repository.dart
└── usecases/         # Plural: login_usecase.dart, logout_usecase.dart

data/
├── datasources/       # Plural
│   ├── user_remote_datasource.dart
│   └── user_local_datasource.dart
├── models/            # Singular: user_model.dart
└── repositories/      # Plural: user_repository_impl.dart

presentation/
├── pages/             # Singular: login_page.dart
├── providers/         # Plural: auth_providers.dart
└── widgets/           # Plural: login_form.dart
```

## Dependency Injection

**Providers didefinisikan di `presentation/providers/`:**

```dart
// Remote DataSource Provider
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl();
});

// Local DataSource Provider
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl();
});

// Repository Provider - depends on both datasources
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
  );
});

// Usecase Provider
final loginUsecaseProvider = Provider<LoginUsecase>((ref) {
  return LoginUsecase(ref.watch(authRepositoryProvider));
});
```

## Functional Error Handling (fpdart)

### Either Pattern

Project menggunakan **fpdart** untuk explicit error handling. Semua repository dan usecase method mengembalikan `Either<Failure, T>`.

```dart
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';

// Repository interface - return Either
abstract class AuthRepository {
  Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params});
  Future<Either<Failure, UserEntity?>> getUserFromStorage();
  Future<Either<Failure, bool>> hasValidToken();
}

// Repository implementation
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  @override
  Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params}) async {
    try {
      // 1. Get from remote via remote datasource
      final (user, tokens) = await remoteDataSource.login(...);

      // 2. Save to local via local datasource
      await localDataSource.saveTokens(tokens);
      await localDataSource.saveUser(user);

      return Right(AuthSessionEntity(user: user, tokens: tokens));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }
}
```

### Handling Either in Providers

Gunakan `.fold()` untuk handle Either result:

```dart
Future<bool> login({required String identifier, required String password}) async {
  state = state.copyWith(isLoading: true, error: null);

  final result = await _loginUsecase(params);

  return result.fold(
    (failure) {
      state = state.copyWith(isLoading: false, error: failure.message);
      return false;
    },
    (session) {
      ref.read(authSessionProvider.notifier).setUser(session.user);
      state = state.copyWith(isLoading: false);
      return true;
    },
  );
}
```

### Failure Hierarchy

```
Failure (base)
├── ServerFailure       # API/Server errors
├── CacheFailure        # Storage/Cache errors
├── NetworkFailure      # Internet connection errors
├── AuthFailure         # Authentication/Authorization errors
└── ValidationFailure   # Input validation errors (with fieldErrors)
```

### Exception Hierarchy (Data Layer Only)

```
AppException (base) - thrown by data sources
├── ServerException    # API errors (with statusCode)
└── CacheException    # Storage errors
```

## State Management

Uses **Riverpod 3.x** with the `Notifier` pattern:
- `Notifier` extends `Notifier<T>` for state management
- `Provider` for dependency injection
- State classes extend `Equatable` for proper comparison
- Async operations handle `Either` results with `.fold()`

### State Pattern with Equatable

```dart
import 'package:equatable/equatable.dart';

class AuthSessionState extends Equatable {
  final UserEntity? user;
  final bool isLoading;
  final bool isInitialized;

  const AuthSessionState({
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
  });

  bool get isAuthenticated => user != null;

  AuthSessionState copyWith({...}) { ... }

  @override
  List<Object?> get props => [user, isLoading, isInitialized];
}
```

## Routing

**go_router** with:
- Global redirect logic for auth state (auto-redirect logged-in users)
- Custom transition pages (`CustomTransitionPage` with `slideFromBottom`, `scale`)
- Routes defined in `lib/app/router/app_router.dart`

## Networking

Two Dio clients based on authentication requirement:

**UnauthenticatedApiClient** (`lib/core/network/api_client.dart`):
- For requests that do NOT require authentication (login, register, refresh token)
- Uses only `LogInterceptor` (no token refresh)
- Used directly in datasources for auth endpoints

**AuthenticatedApiClient** (`lib/core/network/api_client.dart`):
- For requests that require authentication
- Uses `TokenRefreshInterceptor` for automatic token refresh
- Uses `LogInterceptor` for request/response logging
- Base URL from environment variable (`--dart-define=baseUrl=...`)

Error handling via `failureFromDioException` in `lib/core/errors/failures.dart`.

## Storage

Two storage layers:
1. **SecureStorage** (`flutter_secure_storage`) - Tokens, sensitive user data
   - Keys defined in `SecureStorageKeys` enum
   - **Data stored as structured objects** (AuthTokenEntity, UserModel)
2. **LocalStorage** (`shared_preferences`) - App preferences, non-sensitive data
   - Keys defined in `StorageKeys` enum

### Storage Keys

```dart
abstract final class SecureStorageKeys {
  static const String authTokens = 'auth_tokens';  // AuthTokenEntity as JSON
  static const String userData = 'user_data';     // UserModel as JSON
}
```

## Form Validation

Uses **form_builder_validators** with `FormBuilderValidators.compose()` for complex validation chains.

## SnackBar Usage

Gunakan `ScaffoldMessenger` dengan `hideCurrentSnackBar()` untuk mencegah penumpukan SnackBar saat menampilkan pesan error berulang:

```dart
// ✅ BENAR - Hapus SnackBar sebelum menampilkan yang baru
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

// ❌ SALAH - SnackBar bisa menumpuk jika dipanggil berulang kali
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(errorMessage)),
);
```

**Catatan:** Jangan gunakan `key` pada SnackBar untuk deduplikasi — pendekatan `hideCurrentSnackBar()` lebih reliable.

## Key Patterns

### Entity vs Model
- **Entities** (`lib/features/*/business/entities/`): 
  - Pure domain objects extending `Equatable`
  - No JSON serialization
  - Used in Business and Presentation layers
- **Models** (`lib/features/*/data/models/`): 
  - Extend entities
  - Add `fromJson()`/`toJson()` methods
  - Used in Data layer for serialization

### Complete Dependency Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     PRESENTATION LAYER                        │
│   Widgets → Providers → Notifiers                           │
└─────────────────────────────┬───────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                      BUSINESS LAYER                          │
│   Entities ← Usecases ← Repository Interfaces                │
│                  (Either<Failure, T>)                        │
└─────────────────────────────┬───────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                        DATA LAYER                           │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                    DATASOURCES                       │   │
│  │  ┌──────────────────┐   ┌──────────────────────┐  │   │
│  │  │ Remote DataSource │   │ Local DataSource       │  │   │
│  │  │ (throw ServerExc)│   │ (throw CacheException)│  │   │
│  │  └────────┬─────────┘   └──────────┬───────────┘  │   │
│  └───────────│──────────────────────│──────────────┘   │
│              │                      │                   │
│  ┌───────────▼──────────────────────▼──────────────┐   │
│  │            Repository Implementation             │   │
│  │        (catch → Either<Failure, T>)              │   │
│  └────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### Complete Error Flow

```
1. DataSource throws ServerException/CacheException
         ↓
2. RepositoryImpl catches and returns Left(Failure)
         ↓
3. Usecase passes through Either
         ↓
4. Provider handles with .fold()
         ↓
5. UI shows error or success state
```

### Caching Strategy

**Different cache behavior based on operation criticality:**

```
┌────────────────────────────────────────────────────────────────┐
│ AUTH OPERATION              │ CACHE BEHAVIOR                       │
├────────────────────────────┼────────────────────────────────────┤
│ Login                      │ MANDATORY (blocking)                │
│                            │ - Gagal cache = gagal login        │
│                            │ - Pastikan offline mode work        │
├────────────────────────────┼────────────────────────────────────┤
│ Get Current User           │ NON-BLOCKING                        │
│                            │ - Gagal cache = ignore             │
│                            │ - User sudah logged in dari login   │
├────────────────────────────┼────────────────────────────────────┤
│ Get from Storage           │ MANDATORY (blocking)                │
│ (Offline Mode)             │ - Gagal baca = gagal akses         │
└────────────────────────────┴────────────────────────────────────┘
```

**Contoh di Repository:**

```dart
// LOGIN - MANDATORY cache (blocking)
@override
Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params}) async {
  try {
    // 1. PRIMARY: Get from remote
    final (user, tokens) = await remoteDataSource.login(...);

    // 2. MANDATORY: Save to local (jika gagal = login gagal)
    await Future.wait([
      localDataSource.saveTokens(tokens),
      localDataSource.saveUser(user),
    ]);

    return Right(AuthSessionEntity(user: user, tokens: tokens));
  } on ServerException catch (e) {
    return Left(ServerFailure(message: e.message));
  } on CacheException catch (_) {
    // Cache gagal = user tidak bisa offline mode = login gagal
    return const Left(CacheFailure(message: 'Login gagal menyimpan data offline'));
  }
}

// GET CURRENT USER - NON-BLOCKING cache
@override
Future<Either<Failure, UserEntity>> getCurrentUser() async {
  try {
    final user = await remoteDataSource.getCurrentUser();

    // NON-BLOCKING: Update cache (gagal = ignore)
    _tryCache(() => localDataSource.saveUser(user));

    return Right(user);
  } on ServerException catch (e) {
    return Left(ServerFailure(message: e.message));
  }
}
```
```

## Auth Flow

1. User enters credentials in `LoginForm`
2. `LoginFormNotifier` calls `LoginUsecase`
3. `AuthRemoteDataSource` calls API, returns `(UserModel, AuthTokenModel)`
4. `AuthRepository`:
   - If remote SUCCESS → saves to `AuthLocalDataSource` (for offline)
   - If remote FAILS → returns error, no cache update
5. `AuthSessionNotifier` updates state with user data
6. `GoRouter` redirects based on `authSessionProvider` state
7. **Offline Mode:**
   - App reads from `AuthLocalDataSource` when disconnected
   - Shows cached data instead of empty/error screen
8. **Token Refresh Flow:**
   - On 401 response, `TokenRefreshInterceptor` attempts refresh
   - If refresh succeeds, new tokens saved to `SecureStorage.authTokens` and pending requests retried
   - If refresh fails, auth data cleared, `onAuthFailure` callback triggers
   - `MyApp` listens to `authSessionProvider` and redirects to `/onboarding`

### Auth State Management
- `authSessionProvider` - Global session state (isAuthenticated, currentUser)
- `loginFormProvider` - Form UI state only (isLoading, error)
- `TokenRefreshInterceptor.onAuthFailure` - Static callback for token refresh failures

## Important Conventions

- Use **abstract final class** for singletons and utility classes (not static classes)
- All entities extend `Equatable` with `props` for value equality
- All state classes extend `Equatable` for proper Riverpod state comparison
- State classes use `copyWith` for immutable updates
- Form widgets extend `ConsumerStatefulWidget` for Riverpod integration
- Use `ref.listen` for side effects (navigation, snackbars)
- Use `ref.watch` for reactive UI updates
- Colors centralized in `AppColors` class (`lib/app/theme/app_colors.dart`)
- Font family: **Plus Jakarta Sans** (configured in `AppTheme`)

**Rule:** Dependencies only flow inward. Never from Data to Business or Business to Presentation.

## Package Usage Policy

**DILARANG menggunakan package di luar yang sudah terinstall di `pubspec.yaml`.**

Package yang saat ini tersedia:
- `flutter_riverpod` | `go_router` | `dio` | `flutter_secure_storage`
- `shared_preferences` | `form_builder_validators` | `internet_connection_checker_plus`
- `flutter_svg` | `carousel_slider` | `cupertino_icons`
- `fpdart` | `equatable` | `pinput` | `google_sign_in`
- `camerawesome` | `image` | `path_provider`

### google_sign_in v7.2.0 Usage Guide

Panduan penggunaan google_sign_in v7.2.0 di project ini:

```dart
import 'package:google_sign_in/google_sign_in.dart';

// 1. Gunakan singleton instance (bukan constructor baru)
final GoogleSignIn googleSignIn = GoogleSignIn.instance;

// 2. Initialize wajib dipanggil sekali sebelum method lain
await googleSignIn.initialize(
  serverClientId: AppConfig.googleServerClientId,
);

// 3. Untuk sign-in, gunakan authenticate() (bukan signIn())
final GoogleSignInAccount account = await googleSignIn.authenticate();

// 4. Untuk dapat token, gunakan .authentication (getter, bukan method)
final String? idToken = account.authentication.idToken;
// NOTE: Tidak ada accessToken di versi ini - hanya idToken
```

**Catatan penting:**
- `GoogleSignIn.instance` - Singleton, jangan buat instance baru dengan `GoogleSignIn()`
- `initialize()` - WAJIB dipanggil sekali sebelum `authenticate()`
- `authenticate()` - Method untuk trigger sign-in flow (bukan `signIn()`)
- `account.authentication` - Getter, bukan method (tanpa `()`)
- `GoogleSignInAuthentication` hanya memiliki `idToken`, TIDAK ada `accessToken`

### camerawesome v2.5.0 Usage Guide

Plugin camera Flutter dengan UI bawaan yang mendukung capture foto, streaming, perekaman video, switch sensor, autofocus, flash, filters, dan image analysis.

#### Setup dan Permissions

**Android** - `android/app/build.gradle`:
```groovy
android {
    defaultConfig {
        minSdkVersion 21
    }
}
```

**Android** - `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-feature android:name="android.hardware.camera" android:required="true" />
<uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
```

**iOS** - `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera permission is required for KYC document capture</string>
<key>NSMicrophoneUsageDescription</key>
<string>Microphone permission is required for video recording</string>
```

#### Built-in UI (CameraAwesomeBuilder.awesome)

UI bawaan yang siap pakai:

```dart
import 'package:camerawesome/camerawesome_plugin.dart';

CameraAwesomeBuilder.awesome(
  saveConfig: SaveConfig.photo(
    pathBuilder: (sensors) async {
      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      return SingleCaptureRequest(
        '${dir.path}/photo_$timestamp.jpg',
        sensors.first,
      );
    },
  ),
  sensorConfig: SensorConfig.single(
    sensor: Sensor.position(SensorPosition.back),
    flashMode: FlashMode.auto,
    aspectRatio: CameraAspectRatios.ratio_4_3,
  ),
  onMediaCaptureEvent: (event) {
    if (event.status == MediaCaptureStatus.success && event.isPicture) {
      event.captureRequest.when(
        single: (single) {
          debugPrint('Photo saved: ${single.file?.path}');
        },
        multiple: (multiple) { /* handle multiple */ },
      );
    }
  },
)
```

#### Custom UI (CameraAwesomeBuilder.custom)

Kontrol penuh UI dengan builder kustom:

```dart
CameraAwesomeBuilder.custom(
  saveConfig: SaveConfig.photo(
    pathBuilder: (sensors) async {
      final dir = await getTemporaryDirectory();
      return SingleCaptureRequest(
        '${dir.path}/photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
        sensors.first,
      );
    },
  ),
  sensorConfig: SensorConfig.single(
    sensor: Sensor.position(SensorPosition.back),
    flashMode: FlashMode.auto,
  ),
  builder: (cameraState, previewSize, previewRect) {
    return cameraState.when(
      onPreparingCamera: (state) =>
          const Center(child: CircularProgressIndicator()),
      onPhotoMode: (state) => CustomPhotoUI(state),
      onVideoMode: (state) => CustomVideoUI(state),
      onVideoRecordingMode: (state) => CustomRecordingUI(state),
    );
  },
)
```

#### Six Camera States

| State | Description |
|-------|-------------|
| `PreparingCameraState` | Camera initializing |
| `PhotoCameraState` | Ready for photos |
| `VideoCameraState` | Ready for video |
| `VideoRecordingCameraState` | Actively recording |
| `PreviewCameraState` | Preview-only mode |
| `AnalysisCameraState` | Analysis-only mode |

#### Complete KYC KTP Scanner Example

```dart
import 'package:camerawesome/camerawesome_plugin.dart';
import 'dart:io';

class ScanKtpPage extends StatefulWidget {
  const ScanKtpPage({super.key});

  @override
  State<ScanKtpPage> createState() => _ScanKtpPageState();
}

class _ScanKtpPageState extends State<ScanKtpPage> {
  String? _frontImagePath;
  String? _backImagePath;
  int _captureStep = 0; // 0: front, 1: back, 2: done

  @override
  Widget build(BuildContext context) {
    if (_captureStep == 2) {
      return _buildPreviewPage();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: CameraAwesomeBuilder.custom(
        saveConfig: SaveConfig.photo(
          pathBuilder: (sensors) async {
            final dir = await getTemporaryDirectory();
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            return SingleCaptureRequest(
              '${dir.path}/ktp_${_captureStep}_$timestamp.jpg',
              sensors.first,
            );
          },
        ),
        sensorConfig: SensorConfig.single(
          sensor: Sensor.position(SensorPosition.back),
          flashMode: FlashMode.off,
        ),
        builder: (cameraState, previewSize, previewRect) {
          return cameraState.when(
            onPreparingCamera: (state) =>
                const Center(child: CircularProgressIndicator()),
            onPhotoMode: (state) => _buildCameraUI(state),
            onVideoMode: (state) => _buildCameraUI(state),
            onVideoRecordingMode: (state) => _buildCameraUI(state),
          );
        },
        onMediaCaptureEvent: (event) {
          if (event.status == MediaCaptureStatus.success && event.isPicture) {
            event.captureRequest.when(
              single: (single) {
                setState(() {
                  if (_captureStep == 0) {
                    _frontImagePath = single.file?.path;
                    _captureStep = 1;
                  } else {
                    _backImagePath = single.file?.path;
                    _captureStep = 2;
                  }
                });
              },
              multiple: (multiple) {},
            );
          }
        },
      ),
    );
  }

  Widget _buildCameraUI(PhotoCameraState state) {
    return Stack(
      children: [
        // Camera preview
        Positioned.fill(child: state.cameraPreview),
        // KTP overlay guide
        Positioned.fill(child: CustomPaint(painter: KtpOverlayPainter())),
        // Controls
        Positioned(
          bottom: 60,
          left: 0,
          right: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _captureStep == 0
                    ? 'Pindai sisi DEPAN KTP'
                    : 'Pindai sisi BELAKANG KTP',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              SizedBox(height: 20),
              GestureDetector(
                onTap: () => state.takePhoto(),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: Container(
                    margin: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewPage() {
    return Scaffold(
      appBar: AppBar(title: Text('Preview KTP')),
      body: Column(
        children: [
          if (_frontImagePath != null) Image.file(File(_frontImagePath!)),
          if (_backImagePath != null) Image.file(File(_backImagePath!)),
          ElevatedButton(
            onPressed: () => _uploadImages(),
            child: Text('Upload'),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadImages() async {
    // Implement upload logic
  }
}

class KtpOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rectWidth = size.width * 0.9;
    final rectHeight = rectWidth * 0.63;
    final left = (size.width - rectWidth) / 2;
    final top = (size.height - rectHeight) / 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, rectWidth, rectHeight),
        Radius.circular(12),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

#### Sensor Configuration

```dart
// Single sensor
sensorConfig: SensorConfig.single(
  sensor: Sensor.position(SensorPosition.back), // atau .front
  flashMode: FlashMode.auto,
  aspectRatio: CameraAspectRatios.ratio_4_3, // atau ratio_16_9
)

// Multiple sensors (multi-camera)
sensorConfig: SensorConfig.multiple(
  sensors: [
    Sensor.position(SensorPosition.back),
    Sensor.position(SensorPosition.front),
  ],
  flashMode: FlashMode.auto,
  aspectRatio: CameraAspectRatios.ratio_16_9,
)
```

#### SaveConfig Factories

| Factory | Description |
|---------|-------------|
| `SaveConfig.photo()` | Photos only |
| `SaveConfig.video()` | Videos only |
| `SaveConfig.photoAndVideo()` | Both modes |

```dart
saveConfig: SaveConfig.photo(
  exifPreferences: ExifPreferences(saveGpsLocation: true),
  mirrorFrontCamera: true,
)
```

#### Flash Modes

```dart
FlashMode.auto    // Otomatis
FlashMode.always  // Selalu on
FlashMode.off     // Selalu off
```

#### Sensor Control (via state)

```dart
// Flash
sensorConfig.switchCameraFlash()
sensorConfig.setFlashMode(FlashMode.auto)

// Zoom (0.0 - 1.0)
sensorConfig.setZoom(0.5)

// Aspect ratio
sensorConfig.setAspectRatio(CameraAspectRatios.ratio_16_9)

// Switch camera
state.switchCameraSensor(
  aspectRatio: CameraAspectRatios.ratio_4_3,
)
```

#### Video Recording

```dart
saveConfig: SaveConfig.photoAndVideo(
  videoOptions: VideoOptions(
    enableAudio: true,
    ios: CupertinoVideoOptions(fps: 30),
    android: AndroidVideoOptions(
      bitrate: 6000000,
      quality: VideoRecordingQuality.fhd,
    ),
  ),
)

// Start recording
videoState.startRecording()

// Stop recording
videoRecordingState.stopRecording()

// Pause/Resume
videoRecordingState.pauseRecording()
videoRecordingState.resumeRecording()
```

#### Image Analysis (for ML/OCR)

```dart
CameraAwesomeBuilder.custom(
  imageAnalysisConfig: AnalysisConfig(
    androidOptions: const AndroidAnalysisOptions.nv21(width: 1024),
    autoStart: true,
    maxFramesPerSecond: 20,
  ),
  onImageForAnalysis: (analysisImage) async {
    // Process image for barcode/face detection
    return AnalysisStatus.success;
  },
)
```

#### Filter (Live Preview)

```dart
CameraAwesomeBuilder.awesome(
  filter: AwesomeFilter.NoFilter,
  availableFilters: [
    AwesomeFilter.NoFilter,
    AwesomeFilter.AddictiveRed,
    AwesomeFilter.AddictiveBlue,
    AwesomeFilter.Clarendon,
    // ... 30 total filters
  ],
)

// Set filter programmatically
state.setFilter(AwesomeFilter.Sierra)
```

**Available Filters:**
- Basic: NoFilter
- Addictive: AddictiveRed, AddictiveBlue
- Popular: Amaro, Clarendon, Gingham, Hefe, Inkwell, Lo-Fi, Sierra, X-Pro II
- Artistic: Aden, Brooklyn, Crema, Dogpatch, Hudson, Juno, Larks, Ludwig, Moon, Reyes, Stinson, Sutro, Walden, Willow
- Modern: Ashby, Brannan, Ginza, Perpetua, Slumber

#### Stream Properties (Reactive UI)

Properties dengan `$` adalah streams:

```dart
StreamBuilder<SensorConfig>(
  stream: state.sensorConfig$,
  builder: (_, sensorSnapshot) {
    return StreamBuilder<FlashMode>(
      stream: sensorSnapshot.requireData.flashMode$,
      builder: (context, flashSnapshot) {
        return AwesomeFlashButton(
          flashMode: flashSnapshot.requireData,
          onTap: () => sensorSnapshot.requireData.switchCameraFlash(),
        );
      },
    );
  },
)
```

#### Key Differences from camera package

| camera | camerawesome |
|--------|--------------|
| `CameraController` | `CameraAwesomeBuilder` |
| `ResolutionPreset` | `CameraAspectRatios` |
| `takePicture()` | `takePhoto()` |
| Manual lifecycle | Auto handles lifecycle |
| Manual permissions | Built-in permission handling |
| No built-in UI | Built-in customizable UI |

**Catatan penting:**
- Gunakan `state.takePhoto()` bukan `state.capturePhoto()` untuk v2.x
- `CameraAwesomeBuilder.custom()` untuk custom UI
- `CameraAwesomeBuilder.awesome()` untuk UI bawaan
- Properties dengan `$` adalah streams (gunakan StreamBuilder)
- Camera lifecycle otomatis ditangani camerawesome

### image v4.10.1 Usage Guide

Panduan penggunaan image untuk processing foto KYC:

```dart
import 'package:image/image.dart' as img;
import 'dart:io';

// 1. Baca image dari file path
final File file = File(imagePath);
final img.Image? image = img.decodeImage(file.readAsBytesSync());

if (image != null) {
  // 2. Resize jika perlu (untuk optimize storage)
  final img.Image resized = img.copyResize(image, width: 800);

  // 3. Compress sebagai JPEG
  final List<int> jpgBytes = img.encodeJpg(resized, quality: 85);

  // 4. Simpan kembali ke file
  File(outputPath).writeAsBytesSync(jpgBytes);
}
```

**Catatan penting:**
- Gunakan `encodeJpg()` dengan `quality: 80-90` untuk balance kualitas dan ukuran
- `copyResize()` berguna untuk membuat thumbnail atau optimize sebelum upload
- Untuk rotate/flip (misal jika foto terbalik), gunakan `img.copyRotate()` atau `img.flipHorizontal()`

### path_provider v2.1.6 Usage Guide

Package untuk mengakses direktori device (temporary, documents, application support) untuk penyimpanan file.

```dart
import 'package:path_provider/path_provider.dart';
import 'dart:io';

// 1. Dapatkan direktori temporary (dihapus saat app restart)
// Cocok untuk: foto sementara, cache
final tempDir = await getTemporaryDirectory();

// 2. Dapatkan direktori documents (persistent, user-accessible)
// Cocok untuk: file yang perlu persist dan bisa di-export
final docsDir = await getApplicationDocumentsDirectory();

// 3. Dapatkan direktori app support (persistent, hidden dari user)
// Cocok untuk: database, config files
final supportDir = await getApplicationSupportDirectory();

// Contoh: Simpan foto ke temporary dengan timestamp
final timestamp = DateTime.now().millisecondsSinceEpoch;
final filePath = '${tempDir.path}/photo_$timestamp.jpg';
File(filePath).writeAsBytesSync(jpgBytes);
```

**Penggunaan umum:**
- `getTemporaryDirectory()` - File sementara (cache foto KTP sebelum upload)
- `getApplicationDocumentsDirectory()` - File persistent yang bisa di-export
- `getApplicationSupportDirectory()` - File internal app (database, logs)

Jika membutuhkan package tambahan:
1. **Jangan langsung install** - ajukan permintaan dengan penjelasan lengkap
2. Sebutkan nama package, versi yang direkomendasikan, dan alasan kebutuhan
3. Tunggu persetujuan sebelum menambahkan ke `pubspec.yaml`

## Adding New Features

When adding a new feature, follow this checklist:

1. **Create folder structure:**
   ```
   lib/features/[feature_name]/
   ├── business/
   │   ├── entities/
   │   ├── repositories/
   │   └── usecases/
   ├── data/
   │   ├── datasources/
   │   │   ├── [feature]_remote_datasource.dart   # REQUIRED
   │   │   └── [feature]_local_datasource.dart    # REQUIRED
   │   ├── models/
   │   └── repositories/
   └── presentation/
       ├── pages/
       ├── providers/
       └── widgets/
   ```

2. **Define entities in business layer** (extend Equatable, no dependencies on other layers)

3. **Create repository interface in business layer** (return `Either<Failure, T>`)

4. **Implement data sources in data/datasources/**:
   - **Remote data source** - throw `ServerException`, handle API calls
   - **Local data source** - throw `CacheException`, handle storage

5. **Implement repository in data/repositories/**:
   - Inject BOTH datasources
   - Catch exceptions from datasources, return `Either<Failure, T>`

6. **Create usecases in business/usecases/**:
   - Pass through Either from repository

7. **Create providers in presentation/providers/**:
   - Define datasource providers
   - Define repository provider (depends on datasources)
   - Define usecase providers (depends on repository)
   - State extends Equatable
   - Use `.fold()` to handle Either results

8. **Build UI in presentation/pages/ and presentation/widgets/**

9. **Add routes in app_router.dart**

## Environment Variables

```bash
# Required for API calls
--dart-define=baseUrl=https://your-api-url.com
```

## Dependencies

| Package | Version | Usage |
|---|---|---|
| `flutter_riverpod` | 3.4.3 | State management |
| `go_router` | 18.0.1 | Declarative routing |
| `dio` | 5.11.1 | HTTP client for API calls |
| `flutter_secure_storage` | 11.1.0 | Secure storage for tokens |
| `shared_preferences` | 2.5.5 | Local preferences storage |
| `form_builder_validators` | 11.3.0 | Form validation |
| `internet_connection_checker_plus` | 3.1.2 | Network connectivity check |
| `flutter_svg` | 2.3.0 | SVG rendering |
| `carousel_slider` | 5.1.2 | Image carousel widget |
| `cupertino_icons` | 1.0.8 | iOS-style icons |
| `fpdart` | 1.2.0 | Functional programming (Either) |
| `equatable` | 2.1.0 | Value equality |
| `pinput` | 6.0.2 | PIN input widget |
| `google_sign_in` | 7.2.0 | Google authentication |
| `camerawesome` | 2.5.0 | Camera access for KYC document capture |
| `image` | 4.10.1 | Image processing/manipulation |
| `path_provider` | 2.1.6 | Access to device directories for file storage |
