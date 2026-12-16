import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/chatbot/presentation/ai_chat_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/statistics/presentation/statistics_screen.dart';
import '../../features/subjects/presentation/subjects_screen.dart';
import '../../features/tasks/presentation/planner_screen.dart';
import '../../services/auth_service.dart';
import '../../shared/widgets/main_shell.dart';
import 'app_routes.dart';

/// Javlja routeru da ponovo proveri redirect kad se korisnik prijavi/odjavi.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Stream<AuthState> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authService = ref.read(authServiceProvider);
  final refreshNotifier = _AuthRefreshNotifier(authService.authStateChanges);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isLoggedIn = authService.currentSession != null;
      final isAuthRoute = AppRoutes.authRoutes.contains(state.matchedLocation);

      // Neprijavljen korisnik ide na login.
      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      // Prijavljen korisnik ne treba da vidi login/registraciju.
      if (isLoggedIn && isAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.subjects,
              builder: (context, state) => const SubjectsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.aiChat,
              builder: (context, state) => const AiChatScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.planner,
              builder: (context, state) => const PlannerScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.statistics,
              builder: (context, state) => const StatisticsScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});