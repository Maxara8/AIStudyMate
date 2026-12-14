import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/chatbot/presentation/ai_chat_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/statistics/presentation/statistics_screen.dart';
import '../../features/subjects/presentation/subjects_screen.dart';
import '../../features/tasks/presentation/planner_screen.dart';
import '../../shared/widgets/main_shell.dart';
import 'app_routes.dart';

/// Router je provider, pa će kasnije moći da reaguje na stanje prijave
/// (preusmeravanje na login ako korisnik nije prijavljen).
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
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