import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/profile_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/chatbot/presentation/ai_chat_screen.dart';
import '../../features/chatbot/presentation/chat_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/notes/presentation/note_form_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/statistics/presentation/statistics_screen.dart';
import '../../features/subjects/presentation/subject_detail_screen.dart';
import '../../features/subjects/presentation/subject_form_screen.dart';
import '../../features/subjects/presentation/subjects_screen.dart';
import '../../features/tasks/presentation/planner_screen.dart';
import '../../features/tasks/presentation/task_form_screen.dart';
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
      // ---- Autentifikacija ----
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

      // ---- Beleške (van donje navigacije) ----
      GoRoute(
        path: AppRoutes.notes,
        builder: (context, state) => const NotesScreen(),
        routes: [
          // "new" mora biti pre ":id", da se ne bi shvatilo kao ID.
          GoRoute(
            path: 'new',
            builder: (context, state) => NoteFormScreen(
              initialSubjectId: state.uri.queryParameters['subjectId'],
            ),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) => NoteFormScreen(
              noteId: state.pathParameters['id'],
            ),
          ),
        ],
      ),

      // ---- Profil ----
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),

      // ---- AI razgovori (van donje navigacije) ----
      // "/chat/new" mora biti pre "/chat/:id".
      GoRoute(
        path: AppRoutes.chatNew,
        builder: (context, state) => ChatScreen(
          subjectId: state.uri.queryParameters['subjectId'],
        ),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) => ChatScreen(
          conversationId: state.pathParameters['id'],
        ),
      ),

      // ---- Glavna navigacija (5 tabova) ----
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          // 0: Home
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ]),

          // 1: Subjects (sa podekranima)
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.subjects,
              builder: (context, state) => const SubjectsScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (context, state) => const SubjectFormScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) => SubjectDetailScreen(
                    subjectId: state.pathParameters['id']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) => SubjectFormScreen(
                        subjectId: state.pathParameters['id'],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),

          // 2: AI Chat
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.aiChat,
              builder: (context, state) => const AiChatScreen(),
            ),
          ]),

          // 3: Planner (sa podekranima za zadatke)
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.planner,
              builder: (context, state) => const PlannerScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (context, state) => TaskFormScreen(
                    initialSubjectId: state.uri.queryParameters['subjectId'],
                  ),
                ),
                GoRoute(
                  path: ':id/edit',
                  builder: (context, state) => TaskFormScreen(
                    taskId: state.pathParameters['id'],
                  ),
                ),
              ],
            ),
          ]),

          // 4: Statistics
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