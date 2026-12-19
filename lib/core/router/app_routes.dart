/// Sve putanje aplikacije na jednom mestu, da nema "magičnih stringova".
class AppRoutes {
  AppRoutes._();

  // Autentifikacija (van glavne navigacije)
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const Set<String> authRoutes = {login, register, forgotPassword};

  // Glavna navigacija
  static const String home = '/home';
  static const String subjects = '/subjects';
  static const String aiChat = '/ai-chat';
  static const String planner = '/planner';
  static const String statistics = '/statistics';

  // Predmeti (podekrani)
  static const String subjectNew = '/subjects/new';
  static String subjectDetail(String id) => '/subjects/$id';
  static String subjectEdit(String id) => '/subjects/$id/edit';

  // Zadaci (podekrani u Planner tabu)
  static const String taskNew = '/planner/new';
  static String taskNewForSubject(String subjectId) => '/planner/new?subjectId=$subjectId';
  static String taskEdit(String id) => '/planner/$id/edit';

  // Beleške (van donje navigacije)
  static const String notes = '/notes';
  static const String noteNew = '/notes/new';
  static String noteNewForSubject(String subjectId) => '/notes/new?subjectId=$subjectId';
  static String noteEdit(String id) => '/notes/$id';

  // Profil (van donje navigacije)
  static const String profile = '/profile';

  // AI razgovori (van donje navigacije)
  static const String chatNew = '/chat/new';
  static String chatNewForSubject(String subjectId) => '/chat/new?subjectId=$subjectId';
  static String chatDetail(String id) => '/chat/$id';
}