import 'package:go_router/go_router.dart';
import 'package:simas_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:simas_mobile/features/auth/presentation/pages/tos_page.dart';

final appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: <RouteBase>[
    GoRoute(path: '/onboarding', builder: (context, state) => OnboardingPage()),
    GoRoute(path: '/tos', builder: (context, state) => TosPage()),
    GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(path: '/register', builder: (context, state) => RegisterPage()),
  ],
);
