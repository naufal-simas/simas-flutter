import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/router/router_transitions.dart';
import 'package:simas_mobile/features/auth/presentation/pages/dashboard_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/otp_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_sso_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/tos_page.dart';
import 'package:simas_mobile/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/kyc_face_page.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/kyc_ktp_page.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/onboarding_kyc_face_page.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/onboarding_kyc_page.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/scan_ktp_page.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/waiting_kyc_verification_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _authPages = [
  '/onboarding',
  '/login',
  '/register',
  '/register-sso',
  '/tos',
  '/otp-register-email',
];

const _kycPages = [
  '/onboarding-kyc',
  '/scan-ktp',
  '/kyc-ktp',
  '/onboarding-kyc-face',
  '/kyc-face',
  '/wait-kyc-verification',
];

/// Notifier untuk refresh router saat auth state berubah
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthSessionState>(
      authSessionProvider,
      (previous, next) => notifyListeners(),
    );
  }
}

/// Provider untuk RouterNotifier
final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Provider untuk GoRouter yang reaktif terhadap perubahan authSessionProvider
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: notifier,
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = ref.read(authSessionProvider);
      final location = state.matchedLocation;

      // 1. Jika auth session belum selesai diinisialisasi, tetap di /splash
      if (!authState.isInitialized) {
        return location == '/splash' ? null : '/splash';
      }

      final isLoggedIn = authState.isAuthenticated;

      // 2. Setelah terinisialisasi, jika posisi masih di /splash, redirect ke tujuan
      if (location == '/splash') {
        if (isLoggedIn) {
          final onboardingStatus = authState.user?.onboardingStatus;
          if (onboardingStatus == 'need_kyc') {
            return '/onboarding-kyc';
          } else if (onboardingStatus == 'pending_verification') {
            return '/wait-kyc-verification';
          }
          return '/dashboard';
        }
        return '/onboarding';
      }

      // 3. Jika user logged in, cek status KYC untuk redirect
      if (isLoggedIn) {
        final onboardingStatus = authState.user?.onboardingStatus;

        // Jika perlu redirect KYC dan bukan di halaman KYC, redirect
        if (onboardingStatus != null && !_kycPages.contains(location)) {
          if (onboardingStatus == 'need_kyc') {
            return '/onboarding-kyc';
          } else if (onboardingStatus == 'pending_verification') {
            return '/wait-kyc-verification';
          }
        }

        // Jika onboarding sudah completed dan di halaman KYC, redirect ke dashboard
        if (onboardingStatus == null && _kycPages.contains(location)) {
          return '/dashboard';
        }
      }

      // 4. Jika sudah login tapi mengakses auth pages, redirect ke dashboard
      if (isLoggedIn && _authPages.contains(location)) {
        return '/dashboard';
      }

      // 5. Jika belum login dan mengakses protected pages, redirect ke onboarding
      if (!isLoggedIn && !_authPages.contains(location)) {
        return '/onboarding';
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const SplashPage(),
            transitionsBuilder: fade,
          );
        },
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const OnboardingPage(),
            transitionsBuilder: fade,
          );
        },
      ),
      GoRoute(
        path: '/dashboard',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const DashboardPage(),
            transitionsBuilder: slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: '/tos',
        pageBuilder: (context, state) {
          final returnAgreement =
              state.uri.queryParameters['return_agreement'] == 'true';

          return CustomTransitionPage(
            key: state.pageKey,
            child: TosPage(returnAgreement: returnAgreement),
            transitionsBuilder: slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const LoginPage(),
            transitionsBuilder: scale,
          );
        },
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const RegisterPage(),
            transitionsBuilder: scale,
          );
        },
      ),
      GoRoute(
        path: '/register-sso',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, String>?;

          return CustomTransitionPage(
            key: state.pageKey,
            child: RegisterSsoPage(
              name: extra?['name'] ?? '',
              email: extra?['email'] ?? '',
              tempUserId: extra?['tempUserId'] ?? '',
            ),
            transitionsBuilder: scale,
          );
        },
      ),
      GoRoute(
        path: '/otp-register-email',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const OtpPage(),
            transitionsBuilder: scale,
          );
        },
      ),
      GoRoute(
        path: '/onboarding-kyc',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const OnboardingKycPage(),
            transitionsBuilder: scaleDown,
          );
        },
      ),
      GoRoute(
        path: '/scan-ktp',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const ScanKtpPage(),
            transitionsBuilder: slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: '/kyc-ktp',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const KycKtpPage(),
            transitionsBuilder: slideFromRight,
          );
        },
      ),
      GoRoute(
        path: '/onboarding-kyc-face',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const OnboardingKycFacePage(),
            transitionsBuilder: slideFromRight,
          );
        },
      ),
      GoRoute(
        path: '/kyc-face',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const KycFacePage(),
            transitionsBuilder: scale,
          );
        },
      ),
      GoRoute(
        path: '/wait-kyc-verification',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const WaitingKycVerificationPage(),
            transitionsBuilder: scale,
          );
        },
      ),
    ],
  );
});
