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
}