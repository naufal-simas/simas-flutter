# KYC Flow

Feature code: `lib/features/kyc/`. The router sends a logged-in user here when `user.onboardingStatus == 'need_kyc'` (see `docs/auth-flow.md`).

## Screens

Routes are defined in `lib/app/router/app_router.dart`.

1. `/onboarding-kyc` (`OnboardingKycPage`) → `push('/scan-ktp')`.
2. `/scan-ktp` (`ScanKtpPage`): camera capture and auto-crop (see `docs/packages/camerawesome.md`). The cropped image is saved with `KycSessionNotifier.saveKtpImage()` → `pushReplacement('/kyc-ktp')`.
3. `/kyc-ktp` (`KycKtpPage`): loads the saved KTP image (`loadKtpImage`) and runs OCR with `ScanKtpUsecase` to pre-fill `KycKtpForm`. The OCR result is a raw `Map` and is not stored. The province, regency, district and village dropdowns load their options by calling `getProvincesUsecaseProvider`, `getRegenciesUsecaseProvider`, `getDistrictsUsecaseProvider` and `getVillagesUsecaseProvider` directly from `KycKtpForm` (the `FutureProvider`s in `wilayah_provider.dart` exist but no page or widget uses them). Submitting calls `saveFormData()` → `go('/onboarding-kyc-face')`. Retaking the photo calls `deleteKtpImage()` → `pushReplacement('/scan-ktp')`.
4. `/onboarding-kyc-face` (`OnboardingKycFacePage`) → `push('/kyc-face')`.
5. `/kyc-face` (`KycFacePage`): live face check (see `docs/packages/face-detection-tflite.md`). The photo is saved with `saveKycFace()` → `pushReplacement('/wait-kyc-verification')`.
6. `/wait-kyc-verification` (`WaitingKycVerificationPage`): currently a placeholder. It shows a hard-coded `Text` and a button with an empty `onPressed`.

The router moves a user with `onboardingStatus == 'pending_verification'` to `/wait-kyc-verification`.

## State and storage

- `kycSessionProvider` (`KycSessionNotifier`): holds `ktpImage`, `kycFormData`, `kycFace`, per-action loading flags and `error`.
- Local data (`KycLocalDataSource`) is stored in `SecureStorage` under `SecureStorageKeys.ktpImage` (image path model), `kycFormData` (form model) and `kycFace` (face image path).
- `KycRemoteDataSource` only exposes KTP OCR (`AppConfig.ocrBaseUrl`, `POST /api/extract-ktp`) and the wilayah lookups (`AppConfig.wilayahBaseUrl`, `/api/provinces.json`, `/api/regencies/<code>.json`, `/api/districts/<code>.json`, `/api/villages/<code>.json`). It makes no call that submits the KYC data. Both use `UnauthenticatedClient`.
- Usecases and providers follow the usual layout: `kyc_provider_dependencies.dart` wires datasources → repository → usecases.
