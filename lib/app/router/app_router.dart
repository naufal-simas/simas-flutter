import 'package:flutter/material.dart';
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
import 'package:simas_mobile/features/kyc/presentation/pages/onboarding_kyc_page.dart';
import 'package:simas_mobile/features/kyc/presentation/pages/waiting_kyc_verification_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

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
        return isLoggedIn ? '/dashboard' : '/onboarding';
      }

      const authPages = [
        '/onboarding',
        '/login',
        '/register',
        '/register-sso',
        '/tos',
        '/otp-register-email',
      ];

      // 3. Jika sudah login tapi mengakses auth pages, redirect ke dashboard
      if (isLoggedIn && authPages.contains(location)) {
        return '/dashboard';
      }

      // 4. Jika belum login dan mengakses protected pages, redirect ke onboarding
      if (!isLoggedIn && !authPages.contains(location)) {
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
              phoneNumber: extra?['phoneNumber'] ?? '',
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
