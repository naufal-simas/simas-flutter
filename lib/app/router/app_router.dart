import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/router/router_transitions.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';
import 'package:simas_mobile/features/auth/presentation/pages/dashboard_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_sso_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/tos_page.dart';

final appRouter = GoRouter(
  initialLocation: '/onboarding',
  redirect: (context, state) async {
    final location = state.matchedLocation;
    final accessToken = await SecureStorage.getString(SecureStorageKeys.accessToken);
    final isLoggedIn = accessToken != null && accessToken.isNotEmpty;

    const authPages = ['/onboarding', '/login', '/register', '/register-sso', '/tos'];

    if (isLoggedIn && authPages.contains(location)) {
      return '/dashboard';
    }

    if (!isLoggedIn && !authPages.contains(location)) {
      return '/onboarding';
    }

    return location;
  },
  routes: <RouteBase>[
    GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingPage()),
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
        return CustomTransitionPage(
          key: state.pageKey,
          child: const TosPage(),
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
  ],
);
