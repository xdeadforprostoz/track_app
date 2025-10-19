import 'package:flutter/material.dart';

import 'ui/screens/splash_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/register_screen.dart';
import 'ui/screens/change_password_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/car_selection_screen.dart';
import 'ui/screens/location_selection_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/leaderboard_screen.dart';
import 'ui/screens/news_screen.dart';
import 'ui/screens/info_screen.dart';
import 'ui/screens/achievements_screen.dart';

class AppRouter {
  /// Стартовый экран
  static const String initialRoute = splash;

  // Имена роутов как константы (чтобы не было опечаток)
  static const String splash             = '/splash';
  static const String login              = '/login';
  static const String register           = '/register';
  static const String changePassword     = '/change_password';
  static const String home               = '/home';
  static const String achievements       = '/achievements';

  /// Play на Home → [locationSelection]
  static const String locationSelection  = '/location_selection';

  /// Тап по локации → [carSelection] (можно передавать title через `arguments`)
  static const String carSelection       = '/car_selection';

  static const String profile            = '/profile';
  static const String settings           = '/settings';
  static const String leaderboard        = '/leaderboard';
  static const String news               = '/news';
  static const String info               = '/info';

  static final Map<String, WidgetBuilder> routes = {
    splash:            (_) => const SplashScreen(),
    login:             (_) => const LoginScreen(),
    register:          (_) => const RegisterScreen(),
    changePassword:    (_) => const ChangePasswordScreen(),
    home:              (_) => const HomeScreen(),
    locationSelection: (_) => const LocationSelectionScreen(),
    carSelection:      (_) => const CarSelectionScreen(),
    profile:           (_) => const ProfileScreen(),
    settings:          (_) => const SettingsScreen(),
    leaderboard:       (_) => const LeaderboardScreen(),
    news:              (_) => const NewsScreen(),
    info:              (_) => const InfoScreen(),
    achievements:      (_) => const AchievementsScreen(),
  };
}
