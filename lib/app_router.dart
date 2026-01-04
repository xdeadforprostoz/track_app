import 'package:flutter/material.dart';

import 'ui/screens/splash/splash_screen.dart';
import 'ui/screens/login/login_screen.dart';
import 'ui/screens/register/register_screen.dart';
import 'ui/screens/change_pass/change_password_screen.dart';
import 'ui/screens/home/home_screen.dart';
import 'ui/screens/drive/car_selection_screen.dart';
import 'ui/screens/location/location_selection_screen.dart';
import 'ui/screens/profile/profile_screen.dart';
import 'ui/screens/settings/settings_screen.dart';
import 'ui/screens/leaderboard/leaderboard_screen.dart';
import 'ui/screens/news/news_screen.dart';
import 'ui/screens/info/info_screen.dart';
import 'ui/screens/achievements/achievements_screen.dart';
import 'ui/screens/confirm_code/confirm_code_screen.dart';

class AppRouter {
  /// Стартовый экран
  static const String initialRoute = splash;

  // Имена роутов как константы (чтобы не было опечаток)
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String changePassword = '/change_password';
  static const String home = '/home';
  static const String achievements = '/achievements';

  /// Play на Home → [locationSelection]
  static const String locationSelection = '/location_selection';

  /// Тап по локации → [carSelection]
  static const String carSelection = '/car_selection';

  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String leaderboard = '/leaderboard';
  static const String news = '/news';
  static const String info = '/info';

  static const String confirmCode = '/confirm_code';

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    changePassword: (_) => const ChangePasswordScreen(),
    home: (_) => const HomeScreen(),
    locationSelection: (_) => const LocationSelectionScreen(),
    carSelection: (_) => const CarSelectionScreen(),
    profile: (_) => const ProfileScreen(),
    settings: (_) => const SettingsScreen(),
    leaderboard: (_) => const LeaderboardScreen(),
    news: (_) => const NewsScreen(),
    info: (_) => const InfoScreen(),
    achievements: (_) => const AchievementsScreen(),
    confirmCode: (_) => const ConfirmCodeScreen(),
  };
}
