# Error Handling Details

## Functional Error Handling (fpdart)

### Either Pattern

The project uses **fpdart** for explicit error handling. All repository and usecase methods return `Either<Failure, T>`.

```dart
import 'package:fpdart/fpdart.dart';
import 'package:simas_mobile/core/errors/failures.dart';

// Repository interface - return Either
abstract class AuthRepository {
  Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params});
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<Either<Failure, UserEntity?>> getUserFromStorage();
  Future<Either<Failure, bool>> hasValidToken();
  // ... register, verifyOtp, resendOtp, loginWithGoogle, completeGoogleOAuth, logout, etc.
}

// Repository implementation
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  @override
  Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params}) async {
    try {
      // 1. Get tokens from remote via remote datasource (login returns tokens only, no user)
      final tokens = await remoteDataSource.login(
        identifier: params.identifier,
        password: params.password,
      );

      // 2. Save to local via local datasource
      await localDataSource.saveTokens(tokens);

      return Right(AuthSessionEntity(tokens: tokens));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(failureFromDioException(e));
    } on CacheException catch (_) {
      return const Left(CacheFailure(message: '...')); // Indonesian message
    }
    // The real implementation also ends with a generic `catch (e)` mapped to ServerFailure.
  }
}
```

### Handling Either in Providers

Use `.fold()` to handle the Either result:

```dart
Future<bool> login({required String identifier, required String password}) async {
  state = state.copyWith(isLoading: true, error: null);

  final result = await _loginUsecase(params);

  return result.fold(
    (failure) {
      state = state.copyWith(isLoading: false, error: failure.message);
      return false;
    },
    (session) async {
      // Login returned tokens only, so fetch the user next.
      final tokens = session.tokens;
      final userResult = await _getCurrentUserUsecase();

      userResult.fold(
        // User fetch failed: keep the tokens, user stays null. Login still succeeds.
        (_) => ref.read(authSessionProvider.notifier).setTokens(tokens),
        // One state update for tokens + user avoids multiple router rebuilds.
        (user) => ref.read(authSessionProvider.notifier).setSessionWithUser(
          tokens: tokens,
          user: user,
        ),
      );

      state = state.copyWith(isLoading: false);
      return true;
    },
  );
}
```

### Failure Hierarchy

`Failure` (base) has `message` and an optional `statusCode`.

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
├── CacheException     # Storage errors
├── NetworkException   # Connection errors
└── AuthException      # Authentication errors
```

### DioException → Failure

`failureFromDioException` (`lib/core/errors/failures.dart`) converts Dio errors. The message is taken from the response body (`message`, `error` or `errors`) when present.

| DioException | Failure |
|---|---|
| connection / send / receive timeout, connection error | `NetworkFailure` |
| bad response, status 401 | `AuthFailure` |
| bad response, status 422 | `ValidationFailure` |
| other bad response, cancel, anything else | `ServerFailure` (with `statusCode` for bad responses) |

## Complete Error Flow

```
1. DataSource throws ServerException/CacheException
   (a Dio error may also reach the repository as a DioException)
         ↓
2. RepositoryImpl catches and returns Left(Failure)
   (ServerException → ServerFailure, DioException → failureFromDioException,
    CacheException → CacheFailure)
         ↓
3. Usecase passes through Either
         ↓
4. Provider handles with .fold()
         ↓
5. UI shows error or success state
```

## Caching Strategy

**Auth caching is blocking: a cache failure fails the operation.**

| Auth operation | Cache behavior |
|---|---|
| Login | MANDATORY (blocking). Cache failure = login failure. Makes sure offline mode works. |
| Get Current User | MANDATORY (blocking). Cache failure = sync failure (`CacheFailure`), because the user data must be valid. |
| Get from Storage (offline mode) | MANDATORY (blocking). Read failure = access failure. |

**Example in a Repository:**

```dart
// LOGIN - MANDATORY cache (blocking)
@override
Future<Either<Failure, AuthSessionEntity>> login({required LoginParams params}) async {
  try {
    // 1. PRIMARY: Get tokens from remote
    final tokens = await remoteDataSource.login(...);

    // 2. MANDATORY CACHE: if saving fails, the login fails
    await localDataSource.saveTokens(tokens);

    return Right(AuthSessionEntity(tokens: tokens));
  } on ServerException catch (e) {
    return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
  } on DioException catch (e) {
    return Left(failureFromDioException(e));
  } on CacheException catch (_) {
    // Cache failure = user can't use offline mode = login failure
    return const Left(CacheFailure(message: '...')); // Indonesian message
  }
}

// GET CURRENT USER - MANDATORY cache (blocking)
@override
Future<Either<Failure, UserEntity>> getCurrentUser() async {
  try {
    // 1. PRIMARY: Get from remote
    final user = await remoteDataSource.getCurrentUser();

    // 2. MANDATORY CACHE: if saving fails, the sync fails
    await localDataSource.saveUser(user);

    return Right(user);
  } on ServerException catch (e) {
    return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
  } on DioException catch (e) {
    return Left(failureFromDioException(e));
  } on CacheException catch (_) {
    return const Left(CacheFailure(message: '...')); // Indonesian message
  }
}
```

The KYC repository follows the same pattern: local datasource calls map `CacheException` → `CacheFailure`, remote calls map `ServerException` → `ServerFailure`.
