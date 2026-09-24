import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/features/auth/business/repositories/auth_repository.dart';
import 'package:simas_mobile/features/auth/business/usecases/complete_google_oauth_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/get_current_user_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/login_with_google_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/register_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/resend_otp_usecase.dart';
import 'package:simas_mobile/features/auth/business/usecases/verify_otp_usecase.dart';
import 'package:simas_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:simas_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:simas_mobile/features/auth/data/repositories/auth_repository_impl.dart';

/// Remote data source provider - untuk API calls
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl();
});

/// Local data source provider - untuk local storage (SecureStorage)
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl();
});

/// Repository provider - menggunakan kedua datasource
/// Repository DEPENDS ON datasources (Clean Architecture pattern)
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final localDataSource = ref.watch(authLocalDataSourceProvider);

  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );
});

/// Use case provider - menggunakan repository
final loginUsecaseProvider = Provider<LoginUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginUsecase(repository);
});

/// Use case provider untuk mengambil data user saat ini
final getCurrentUserUsecaseProvider = Provider<GetCurrentUserUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return GetCurrentUserUsecase(repository);
});

/// Use case provider untuk registrasi akun baru
final registerUsecaseProvider = Provider<RegisterUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return RegisterUsecase(repository);
});

/// Use case provider untuk verifikasi OTP
final verifyOtpUsecaseProvider = Provider<VerifyOtpUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return VerifyOtpUsecase(repository);
});

/// Use case provider untuk kirim ulang OTP
final resendOtpUsecaseProvider = Provider<ResendOtpUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return ResendOtpUsecase(repository);
});

/// Use case provider untuk login dengan Google
final loginWithGoogleUsecaseProvider = Provider<LoginWithGoogleUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginWithGoogleUsecase(repository);
});

/// Use case provider untuk complete Google OAuth registration
final completeGoogleOAuthUsecaseProvider = Provider<CompleteGoogleOAuthUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return CompleteGoogleOAuthUsecase(repository);
});
