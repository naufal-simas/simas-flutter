# Architecture Details

## Project Layout

```
lib/
├── main.dart                          # main() + MyApp
├── app/
│   ├── bootstrap/app_bootstrap.dart   # Startup work that must finish before runApp
│   ├── config/app_config.dart         # --dart-define values (baseUrl, googleServerClientId, ocrBaseUrl, wilayahBaseUrl)
│   ├── providers/app_providers.dart   # App-level DI (keychainCleanerProvider)
│   ├── router/                        # app_router.dart, router_transitions.dart
│   └── theme/                         # app_colors.dart (AppColors), app_theme.dart (AppTheme)
├── core/                              # Shared, cross-feature
│   ├── enums/screen_size_type.dart
│   ├── errors/                        # exceptions.dart, failures.dart
│   ├── network/                       # api_client.dart, network_info.dart, token_refresh_interceptor.dart
│   ├── storage/                       # secure_storage.dart, local_storage.dart, keychain_cleaner.dart
│   ├── utils/                         # common_input_formatter, confirm_exit, phone_number_utils, window_size_class_utils
│   └── widgets/                       # app_logo, countdown_timer, custom_app_bar, loading_screen
└── features/
    ├── auth/                          # Login, register + OTP, Google Sign-In, session
    └── kyc/                           # KTP scan + OCR, KYC form, face check
```

Each feature follows the same layout: `business/{entities,repositories,usecases}`, `data/{datasources,models,repositories}`, `presentation/{pages,providers,widgets}` (see "Adding New Features" below).

## DataSources Pattern

**EVERY feature MUST have datasources, both remote and local:**

```
data/
└── datasources/
    ├── [feature]_remote_datasource.dart   # API calls (online)
    └── [feature]_local_datasource.dart     # Storage access (offline)
```

### Remote DataSource
- Handles all API calls
- Throws typed `ServerException` on error
- Uses Dio for HTTP requests

### Local DataSource
- Handles all storage operations
- Throws typed `CacheException` on error
- Uses SecureStorage for sensitive data
- Uses LocalStorage for preferences

## Feature Folder Naming Convention

- Use **snake_case**: `user_profile`, `notifications`, `attendance` (existing features: `auth`, `kyc`)
- Folder names are **plural** for collections: `users`, `products`
- Folder names are **singular** for concepts: `auth`, `profile`

## Layer Naming Convention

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
├── providers/         # DI: [feature]_provider_dependencies.dart (auth_provider_dependencies.dart)
│                      # Notifiers: [name]_provider.dart (auth_session_provider.dart, login_form_provider.dart)
└── widgets/           # Plural: login_form.dart
```

## Dependency Injection

**Providers are defined in `presentation/providers/`** (the wiring lives in `[feature]_provider_dependencies.dart`; app-level providers live in `lib/app/providers/app_providers.dart`):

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

## Entity vs Model
- **Entities** (`lib/features/*/business/entities/`): 
  - Pure domain objects extending `Equatable`
  - No JSON serialization
  - Used in Business and Presentation layers
- **Models** (`lib/features/*/data/models/`): 
  - Extend entities
  - Add `fromJson()`/`toJson()` methods
  - Used in Data layer for serialization

## Complete Dependency Flow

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
