import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ⟵ жёсткая фиксация портрета
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/app_background.dart';

/// Локальный замок ориентации: пока экран в дереве — строго портрет.
class _PortraitLock extends StatefulWidget {
  final Widget child;
  const _PortraitLock({required this.child});

  @override
  State<_PortraitLock> createState() => _PortraitLockState();
}

class _PortraitLockState extends State<_PortraitLock>
    with WidgetsBindingObserver {
  Future<void> _apply() =>
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _apply();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _apply();
  }

  @override
  void didUpdateWidget(covariant _PortraitLock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _apply();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _apply();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // при выходе оставляем портрет
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  Future<String> _resolveNextRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt');

    // если токен есть — считаем что пользователь авторизован
    if (token != null && token.isNotEmpty) {
      return '/home';
    }
    return '/login';
  }

  Future<void> _goNext() async {
    final next = await _resolveNextRoute();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(next);
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    // Через 5 секунд идём дальше (home если jwt есть, иначе login)
    _timer = Timer(const Duration(seconds: 5), () async {
      if (!mounted) return;
      await _goNext();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _PortraitLock(
      // ⟵ фиксируем вертикально на сплеше
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        // убираем системные отступы сверху/снизу, чтобы фон был от края до края
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: AppBackground(
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF000000).withOpacity(0.45),
                      offset: const Offset(3, 6),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: RotationTransition(
                  turns: _controller,
                  child: Image.asset(
                    'assets/images/wheel.png',
                    width: 82,
                    height: 82,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
