import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/app_background.dart';

/// Локальный замок ориентации: пока экран в дереве — строго портрет.
class _PortraitLock extends StatefulWidget {
  final Widget child;
  const _PortraitLock({required this.child});

  @override
  State<_PortraitLock> createState() => _PortraitLockState();
}

class _PortraitLockState extends State<_PortraitLock> with WidgetsBindingObserver {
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
    // оставляем портрет как дефолт при выходе
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // базовая адаптация (как в профиле)
    final rawW = w / 360.0;
    final rawH = h / 720.0;
    double s = math.min(rawW, rawH);
    s = s.clamp(0.9, 1.15);

    // нижняя жестовая панель / системная навигация
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(bottomInset, 14.0 * s);

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            top: false,    // мы сами задаем верхний паддинг
            bottom: false, // низ контролируем вручную
            child: Padding(
              padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, adaptiveBottom),
              child: Column(
                children: [
                  // шапка
                  Row(
                    children: [
                      _BackButton(scale: s),
                      SizedBox(width: 10 * s),
                      Expanded(child: _HeaderPill(scale: s)),
                    ],
                  ),
                  SizedBox(height: 12 * s),

                  // список настроек
                  Expanded(
                    child: ListView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 12 * s),
                      children: [
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_email.png',
                          title: 'Изменить почту',
                        ),
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_phone.png',
                          title: 'Изменить номер телефона',
                        ),
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_language.png',
                          title: 'Выбрать язык',
                          materialFallback: Icons.language_rounded,
                        ),
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_gamepad.png',
                          title: 'Настройки управления',
                        ),
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_scales.png',
                          title: 'Пользовательское соглашение',
                        ),
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_book.png',
                          title: 'Условия использования',
                        ),
                        _SettingsTile(
                          scale: s,
                          iconPath: 'assets/settings/ic_help.png',
                          title: 'Помощь',
                        ),
                      ],
                    ),
                  ),

                  // кнопка "Выход"
                  GestureDetector(
                    onTap: () {
                      // TODO: логика выхода
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      height: 56 * s,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD31C),
                        borderRadius: BorderRadius.circular(16 * s),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x80FFD31C),
                            blurRadius: 18 * s,
                            spreadRadius: 1.5 * s,
                            offset: Offset(0, 6 * s),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Выход',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 20 * s,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────── Header / Back ───────────────

class _BackButton extends StatelessWidget {
  const _BackButton({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final btnSize = 44 * s;
    final radius = 12 * s;
    final iconSize = 22 * s;

    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: btnSize,
        height: btnSize,
        decoration: BoxDecoration(
          color: const Color(0x332D2F33),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 6 * s,
              offset: Offset(0, 3 * s),
            ),
          ],
        ),
        child: Center(
          child: Image.asset(
            'assets/profile/ic_back.png',
            width: iconSize,
            height: iconSize,
            color: const Color(0xFFD0D0D0),
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => Icon(
              Icons.arrow_back_rounded,
              color: Colors.white70,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      height: 54 * s,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2E3236),
            Color(0xFF232629),
          ],
        ),
        borderRadius: BorderRadius.circular(12 * s),
        border: Border.all(
          color: const Color(0xFFFFD31C),
          width: 3 * s,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x80FFD31C),
            blurRadius: 14 * s,
            spreadRadius: 1 * s,
            offset: Offset(0, 2 * s),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Настройки',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: 22 * s,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ─────────────── Плитка ───────────────

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.scale,
    required this.iconPath,
    required this.title,
    this.onTap,
    this.materialFallback,
  });

  final double scale;
  final String iconPath;
  final String title;
  final VoidCallback? onTap;
  final IconData? materialFallback;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = BorderRadius.circular(14 * s);
    final tileHeight = 68 * s;
    final horizontalPad = 14 * s;
    final iconSize = 30 * s;
    final chevronSize = 28 * s;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 6 * s,
        horizontal: 4 * s,
      ),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFF53565B),
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 12 * s,
                offset: Offset(0, 6 * s),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap ?? () {},
            child: SizedBox(
              height: tileHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _IconOrFallback(
                      path: iconPath,
                      fallback: materialFallback,
                      size: iconSize,
                    ),
                    SizedBox(width: 14 * s),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18 * s,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ),
                    SizedBox(width: 10 * s),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: chevronSize,
                      color: const Color(0xFFFFD31C),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconOrFallback extends StatelessWidget {
  const _IconOrFallback({
    required this.path,
    this.fallback,
    required this.size,
  });

  final String path;
  final IconData? fallback;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: size,
      height: size,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        if (fallback != null) {
          return Icon(
            fallback,
            size: size,
            color: const Color(0xFFFFD31C),
          );
        }
        return Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white38,
          size: size,
        );
      },
    );
  }
}
