import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/router/router_transitions.dart';
import 'package:simas_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_sso_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/tos_page.dart';

final appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: <RouteBase>[
    GoRoute(path: '/onboarding', builder: (context, state) => OnboardingPage()),
    GoRoute(
      path: '/tos',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: TosPage(),
          transitionsBuilder: slideFromBottom,
        );
      },
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: LoginPage(),
          transitionsBuilder: scale,
        );
      },
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: RegisterPage(),
          transitionsBuilder: scale,
        );
      },
    ),
    GoRoute(
      path: '/register-sso',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, String>;

        return CustomTransitionPage(
          key: state.pageKey,
          child: RegisterSsoPage(
            name: extra['name'] ?? '',
            email: extra['email'] ?? '',
            phoneNumber: extra['phoneNumber'] ?? '',
          ),
          transitionsBuilder: scale,
        );
      },
    ),
  ],
);
