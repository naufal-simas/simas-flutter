# Auth Flow

## App startup

1. `main()` awaits `AppBootstrap.initialize()` before `runApp`. On iOS it clears leftover Keychain data on the first launch after an install (`KeychainCleaner`).
2. `AuthSessionNotifier.build()` starts `_checkAuthStatus()`. The initial state is `isLoading: true, isInitialized: false`, and the router stays on `/splash` until `isInitialized` is true.
3. `_checkAuthStatus()`:
   - No valid token → unauthenticated, `isInitialized: true`.
   - Otherwise cached tokens and user are read from `AuthLocalDataSource` first, so the session is active immediately and works offline.
   - If the device is online and there is no cached user → `getCurrentUser()` fetches it from the API (and caches it).

## Email/phone login

1. `LoginForm` → `LoginFormNotifier.login()` → `LoginUsecase` → `AuthRepository.login()`.
2. `AuthRemoteDataSource.login()` returns **tokens only** (no user). The repository caches them with `AuthLocalDataSource.saveTokens()` (blocking: cache failure = login failure) and returns `AuthSessionEntity(tokens: ...)`.
3. The notifier then calls `GetCurrentUserUsecase`:
   - Success → `authSessionProvider.setSessionWithUser(tokens, user)`, a single state update so the router does not flash a redirect.
   - Failure → `setTokens(tokens)` only. The login still succeeds and the user stays `null`.

## Register + OTP

`RegisterForm` → `RegisterFormNotifier.register()` → pushes `/otp-register-email` → `OtpFormNotifier.verifyOtp()` → `VerifyOtpUsecase` returns an `AuthSessionEntity`, so the user is logged in right after verification. The session is set the same way as login (tokens, then `getCurrentUser`). `resendOtp()` requests a new code.

## Google Sign-In

`LoginPage._handleGoogleSignIn()` obtains an `idToken` (see `docs/packages/google-sign-in.md`) and calls `LoginSsoFormNotifier.loginWithGoogle()` → `LoginWithGoogleUsecase` → `AuthRepository.loginWithGoogle()`, which returns a `GoogleOAuthResult`:
- `GoogleOAuthSuccess(tokens)` → the user already has an account. Tokens are cached and the session is set like a normal login.
- `GoogleOAuthNeedsRegistration` → the page runs `pushReplacement('/register-sso', extra: {name, email, tempUserId})`. `LoginSsoFormNotifier` finishes with `CompleteGoogleOAuthUsecase`.

## Routing after auth

Defined in `lib/app/router/app_router.dart`. `RouterNotifier` listens to `authSessionProvider`, so the redirect re-runs on every session change.
- Session not initialized → `/splash`.
- From `/splash`: not logged in → `/onboarding`. Logged in → `/onboarding-kyc` if `user.onboardingStatus == 'need_kyc'`, `/wait-kyc-verification` if `'pending_verification'`, otherwise `/dashboard`.
- Not logged in → only the auth pages (`/onboarding`, `/login`, `/register`, `/register-sso`, `/tos`, `/otp-register-email`) are reachable. Anything else redirects to `/onboarding`.
- Logged in and opening an auth page → `/dashboard`.
- KYC pages: see `docs/kyc-flow.md`.

## Token refresh

`TokenRefreshInterceptor` (only on `AuthenticatedClient`):
- Adds `Authorization: Bearer <accessToken>` to every request, read from `SecureStorage` (`SecureStorageKeys.authTokens`).
- On a 401 it refreshes once at a time (`QueuedInterceptor`; requests that fail meanwhile are queued): `POST /api/v1/auth/mobile/refresh` through `UnauthenticatedClient` with the stored refresh token.
- Refresh succeeds → new tokens saved to `SecureStorage.authTokens`, queued requests retried.
- Refresh fails → `authTokens` and `userData` are removed from SecureStorage, queued requests fail, and `TokenRefreshInterceptor.onAuthFailure` is called.

`AuthSessionNotifier.build()` registers that callback. `_onAuthFailure` clears local auth data and resets the session (`tokens` null, so `isAuthenticated` is false), and the router then redirects to `/onboarding`.

## Logout

`AuthSessionNotifier.logout()` → `AuthRepository.logout()` (API call to invalidate the tokens, then clear local storage) → session reset.

## Auth state

- `authSessionProvider`: `AuthSessionState(user, tokens, isLoading, isInitialized)`. `isAuthenticated` is true when `tokens` is non-null and `tokens.isValid` (access token not empty).
- `loginFormProvider`: login form UI state only (`isLoading`, `error`).
- Other form notifiers: `registerFormProvider`, `otpFormProvider`, `loginSsoFormProvider`.
- `TokenRefreshInterceptor.onAuthFailure`: static callback for refresh failures.
