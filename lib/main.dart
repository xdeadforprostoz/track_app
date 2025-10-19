import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ⟵ добавлено
import 'app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_typography.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Прячем статус-бар и навигационную панель. Показываются только edge-свайпом.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Делаем панели прозрачными и со светлыми иконками, когда они временно появляются.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
  ));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Track App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        textTheme: const TextTheme(
          headlineSmall: AppTypography.headline,
          bodyMedium: AppTypography.body,
          bodySmall: AppTypography.caption,
        ),
        useMaterial3: true,
      ),
      routes: {
        ...AppRouter.routes,
      },
      initialRoute: AppRouter.initialRoute,
    );
  }
}
