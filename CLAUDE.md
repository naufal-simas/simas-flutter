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
- `camerawesome` | `image` | `path_provider` | `face_detection_tflite`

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

Plugin kamera Flutter yang digunakan untuk pemindaian KTP dan verifikasi wajah KYC. Di project ini, implementasi menggunakan `CameraAwesomeBuilder.awesome` dengan slot builder kustom.

> **File Referensi Implementasi:**
> - `lib/features/kyc/presentation/pages/scan_ktp_page.dart` (Scan KTP + Auto-Crop)
> - `lib/features/kyc/presentation/pages/kyc_face_page.dart` (Face Detection Real-time)

#### Setup & Permissions
- **Android (`android/app/src/main/AndroidManifest.xml`)**:
  ```xml
  <uses-permission android:name="android.permission.CAMERA" />
  <uses-feature android:name="android.hardware.camera" android:required="true" />
  <uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
  ```
- **iOS (`ios/Runner/Info.plist`)**:
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>Camera permission is required for KYC document capture</string>
  ```

#### 1. Re-active Permission & Clean Re-initialization Pattern
Kamera memerlukan listener izin reaktif dan mekanisme retry jika izin sempat ditolak:
```dart
StreamSubscription<bool>? _permissionSubscription;
bool _cameraPermissionDenied = false;
int _cameraBuilderVersion = 0;

@override
void initState() {
  super.initState();
  // Listen perubahan izin kamera
  _permissionSubscription = CamerawesomePlugin.listenPermissionResult()?.listen((granted) {
    if (!mounted) return;
    setState(() => _cameraPermissionDenied = !granted);
  });
}

// Request ulang ketika user menekan tombol retry
Future<void> _requestCameraPermissionAgain() async {
  await CamerawesomePlugin.stop();
  if (!mounted) return;
  setState(() {
    _cameraPermissionDenied = false;
    _cameraBuilderVersion++; // Increment version untuk trigger rebuild bersih
  });
}

@override
void dispose() {
  _permissionSubscription?.cancel();
  super.dispose();
}
```

Bungkus `CameraAwesomeBuilder` dengan `KeyedSubtree`:
```dart
KeyedSubtree(
  key: ValueKey(_cameraBuilderVersion),
  child: CameraAwesomeBuilder.awesome( ... ),
)
```

#### 2. Konfigurasi Standar `CameraAwesomeBuilder.awesome`
Gunakan slot builder untuk kustomisasi UI tanpa membuat kontrol kamera dari awal:

```dart
CameraAwesomeBuilder.awesome(
  sensorConfig: SensorConfig.single(
    sensor: Sensor.position(SensorPosition.back), // atau SensorPosition.front
    aspectRatio: CameraAspectRatios.ratio_4_3,     // atau ratio_1_1
  ),
  previewFit: CameraPreviewFit.contain,
  previewAlignment: Alignment.topCenter,
  onPreviewScaleBuilder: (state) => OnPreviewScale(onScale: (scale) => 1.0), // Lock 1.0x scale
  topActionsBuilder: (state) => AwesomeTopActions(
    state: state,
    children: [BackButton(color: Colors.white)],
  ),
  middleContentBuilder: (state) => const SizedBox.shrink(),
  bottomActionsBuilder: (state) => Padding(
    padding: const EdgeInsets.only(bottom: 50, left: 32, right: 32),
    child: Column(
      children: [
        AwesomeCaptureButton(state: state),
      ],
    ),
  ),
  previewDecoratorBuilder: (state, preview) {
    // preview adalah AnalysisPreview (menyediakan nativePreviewSize, scale, convertFromImage)
    return CustomPaint(painter: ...);
  },
  saveConfig: SaveConfig.photo(
    pathBuilder: (sensors) async {
      final appSupportDir = await getApplicationSupportDirectory();
      final targetDir = await Directory('${appSupportDir.path}/simas').create(recursive: true);
      return SingleCaptureRequest(
        '${targetDir.path}/simas_ktp_${DateTime.now().microsecondsSinceEpoch}.jpg',
        sensors.first,
      );
    },
  ),
  onMediaCaptureEvent: (capture) {
    if (capture.status == MediaCaptureStatus.success && capture.isPicture) {
      capture.captureRequest.when(
        single: (request) {
          final path = request.file?.path;
          if (path != null) {
            // Lakukan pemrosesan foto (misal: crop KTP)
          }
        },
        multiple: (_) {},
      );
    }
  },
)
```

#### 3. Pola Auto-Cropping KTP (`scan_ktp_page.dart`)
1. **Perhitungan Region Crop di `CustomPainter` (`previewDecoratorBuilder`)**:
   Hitung `cameraRect` dari `preview.nativePreviewSize * preview.scale` dan alignment. Hitung rasio KTP (`1.586`), lalu normalisasikan koordinat crop (0.0 - 1.0) relatif terhadap `cameraRect`:
   ```dart
   final frameWidth = math.min(cameraRect.width * 0.9, cameraRect.height * 1.586 * 0.9);
   final frameHeight = frameWidth / 1.586;
   final frameRect = Rect.fromCenter(center: cameraRect.center, width: frameWidth, height: frameHeight);

   // Normalisasi crop region (0.0 - 1.0)
   final normalizedCropRegion = Rect.fromLTRB(
     (frameRect.left - cameraRect.left) / cameraRect.width,
     (frameRect.top - cameraRect.top) / cameraRect.height,
     (frameRect.right - cameraRect.left) / cameraRect.width,
     (frameRect.bottom - cameraRect.top) / cameraRect.height,
   );
   ```
2. **Eksekusi Crop dengan Package `image`**:
   ```dart
   final file = File(path);
   final decoded = img.decodeImage(await file.readAsBytes());
   if (decoded == null) return;

   // WAJIB: Normalisasi rotasi EXIF dari sensor kamera
   final source = img.bakeOrientation(decoded);

   // Tangani perbedaan orientasi preview layar vs sensor
   final previewIsLandscape = previewSize.width > previewSize.height;
   final sourceIsLandscape = source.width > source.height;
   final axesAreRotated = previewIsLandscape != sourceIsLandscape;

   final sourceCropRegion = axesAreRotated
       ? Rect.fromLTRB(cropRegion.top, 1 - cropRegion.right, cropRegion.bottom, 1 - cropRegion.left)
       : cropRegion;
   final cropAspectRatio = axesAreRotated ? 1 / 1.586 : 1.586;

   // Hitung pixel bounds dengan clamping aman
   final requestedWidth = sourceCropRegion.width * source.width;
   final maxWidthForAspect = source.height * cropAspectRatio;
   final cropWidth = math.min(math.min(requestedWidth, maxWidthForAspect), source.width.toDouble());
   final cropHeight = math.min(cropWidth / cropAspectRatio, source.height.toDouble());

   final left = (sourceCropRegion.center.dx * source.width - cropWidth / 2).clamp(0.0, source.width - cropWidth).round();
   final top = (sourceCropRegion.center.dy * source.height - cropHeight / 2).clamp(0.0, source.height - cropHeight).round();

   var cropped = img.copyCrop(
     source,
     x: left,
     y: top,
     width: cropWidth.round().clamp(1, source.width - left),
     height: cropHeight.round().clamp(1, source.height - top),
   );

   if (axesAreRotated) {
     cropped = img.copyRotate(cropped, angle: previewIsLandscape ? 90 : -90);
   }

   final encoded = Uint8List.fromList(img.encodeJpg(cropped, quality: 100));
   await permanentFile.writeAsBytes(encoded);
   await file.delete(); // Hapus file temporary yang belum di-crop
   ```

---

### face_detection_tflite v6.10.1 Usage Guide

Library deteksi wajah dan facial landmark berbasis Google MediaPipe & LiteRT/TensorFlow Lite yang berjalan offline murni. Digunakan untuk live face verification KYC.

> **File Referensi Implementasi:**
> - `lib/features/kyc/presentation/pages/kyc_face_page.dart`

#### 1. Inisialisasi & Lifecycle Detector
```dart
FaceDetector? _faceDetector;

Future<void> _initFaceDetector() async {
  try {
    _faceDetector = await FaceDetector.create(
      model: FaceDetectionModel.frontCamera, // Optimasi untuk kamera selfie/depan
      minFaceSize: 0.3,                      // Minimum fraksi wajah pada frame
    );
  } catch (e) {
    debugPrint('FaceDetector init error: $e');
  }
}

@override
void dispose() {
  _faceDetector?.dispose(); // WAJIB: Bersihkan resource model native
  super.dispose();
}
```

#### 2. Konfigurasi Image Analysis di Camerawesome
Batasi FPS agar pemrosesan model tidak membebani UI thread:
```dart
CameraAwesomeBuilder.awesome(
  sensorConfig: SensorConfig.single(
    sensor: Sensor.position(SensorPosition.front),
    aspectRatio: CameraAspectRatios.ratio_1_1,
  ),
  imageAnalysisConfig: AnalysisConfig(
    androidOptions: const AndroidAnalysisOptions.nv21(width: 640),
    cupertinoOptions: CupertinoAnalysisOptions.bgra8888(),
    autoStart: true,
    maxFramesPerSecond: 5, // 5 FPS sangat cukup untuk KYC dan hemat CPU
  ),
  onImageForAnalysis: (image) => _analyzeImage(image),
  ...
)
```

#### 3. Konversi Stream `AnalysisImage` & Deteksi Wajah
Gunakan extension `.when()` bawaan Camerawesome untuk mengubah frame ke format `JpegImage` secara universal:
```dart
Future<void> _analyzeImage(AnalysisImage analysisImage) async {
  if (_faceDetector == null) return;
  JpegImage? jpegImage;

  try {
    await analysisImage.when(
      nv21: (nv) async => jpegImage = await nv.toJpeg(),
      bgra8888: (bgra) async => jpegImage = await bgra.toJpeg(),
      yuv420: (yuv) async => jpegImage = await yuv.toJpeg(),
      jpeg: (jpeg) => jpegImage = jpeg,
    );

    if (jpegImage == null) return;

    final faces = await _faceDetector!.detectFacesFromBytes(
      jpegImage!.bytes,
      mode: FaceDetectionMode.full, // Mode full untuk mesh, kontur, pose kepala, dan liveness
    );

    if (!mounted) return;
    setState(() {
      _faces = faces;
      _lastAnalysisImage = analysisImage;
    });
  } catch (e) {
    debugPrint('Face detection error: $e');
  }
}
```

#### 4. Transformasi Koordinat Sensor ke Layar Preview
Kamera depan pada smartphone memiliki rotasi sensor 90° dan pencerminan (mirroring).
1. **Konversi Dasar via `AnalysisPreview`**:
   ```dart
   final topLeft = preview.convertFromImage(Offset(box.topLeft.x, box.topLeft.y), analysisImage);
   final bottomRight = preview.convertFromImage(Offset(box.bottomRight.x, box.bottomRight.y), analysisImage);
   final rawFaceRect = Rect.fromLTRB(topLeft.dx, topLeft.dy, bottomRight.dx, bottomRight.dy);
   ```
2. **Koreksi Rotasi 90° CCW + Flip Horizontal (Wajib untuk Kamera Depan)**:
   ```dart
   Rect _rotate90CCWThenFlipHRect(Rect faceRect, Rect previewRect, double leftPadding) {
     return Rect.fromLTRB(
       previewRect.center.dx - (faceRect.bottomRight.dy - previewRect.center.dy) + leftPadding,
       previewRect.center.dy - (faceRect.bottomRight.dx - previewRect.center.dx),
       previewRect.center.dx - (faceRect.topLeft.dy - previewRect.center.dy) + leftPadding,
       previewRect.center.dy - (faceRect.topLeft.dx - previewRect.center.dx),
     );
   }

   Point _rotate90CCWThenFlipHPoint(Point point, Offset pivot, double? leftPadding) {
     return Point(
       pivot.dx - (point.y - pivot.dy) + (leftPadding ?? 0),
       pivot.dy - (point.x - pivot.dx),
       point.z,
     );
   }
   ```

#### 5. Kriteria & Validasi KYC Wajah (`kyc_face_page.dart`)
- **Tepat 1 Wajah**: `faces.length == 1` (tolak jika 0 atau > 1).
- **Wajah di Dalam Frame Cutout**:
  Seluruh 4 sudut `faceRect` (topLeft, topRight, bottomLeft, bottomRight) dan titik kontur wajah (`face.getContour(FaceContourType.face)`) harus berada di dalam batas lingkaran/oval (`cutoutBounds.contains(...)`).
- **Head Euler Angles (Pose Kepala Lurus)**:
  - `face.headEulerAngleX`: Kemiringan atas-bawah (pitch).
  - `face.headEulerAngleY`: Menoleh kiri-kanan (yaw).
  - `face.headEulerAngleZ`: Kemiringan bidang (roll).
- **Liveness & Deteksi Ekspresi**:
  - `face.smilingProbability`: Probabilitas senyum (0.0 - 1.0).
  - `face.leftEyeOpenProbability` & `face.rightEyeOpenProbability`: Deteksi mata terbuka/kedipan.
  - `face.mesh`: 468 titik 3D mesh (contoh validasi kedalaman Z: `face.mesh?[1].z`).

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
| `face_detection_tflite` | 6.10.1 | Real-time face detection & facial landmarks (LiteRT/TFLite) |