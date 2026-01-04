// location_selection_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/app_background.dart';
import '/app_router.dart'; // для имени роута

/// Локальный замок ориентации: пока виджет в дереве — строго портрет.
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
    // оставляем портрет глобальным дефолтом
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class LocationSelectionScreen extends StatelessWidget {
  const LocationSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // === адаптив (как в HomeScreen) ===============================
    // базовая сетка под ширину ~275 и высоту ~680
    final rawScaleW = w / 275.0;
    final rawScaleH = h / 680.0;
    final baseS = math.min(rawScaleW, rawScaleH);

    // раньше: baseS *1.2 → потом *1.1 → теперь делаем компактнее
    // слегка меньше базового масштаба, чтобы всё стало изящнее
    double s = baseS * 0.95;

    if (s < 0.7) s = 0.7;
    if (s > 2.1) s = 2.1;
    // ===============================================================

    // адаптация под нижнюю жестовую панель / home indicator
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(bottomInset, 12.0 * s);

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, adaptiveBottom),
              child: Column(
                children: [
                  _TopBar(scale: s, screenW: w),
                  SizedBox(height: 16 * s),
                  Expanded(child: _LocationsList(scale: s)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===================== Header / Back =====================

class _TopBar extends StatelessWidget {
  const _TopBar({required this.scale, required this.screenW});
  final double scale;
  final double screenW;

  @override
  Widget build(BuildContext context) {
    // базово pillH = w.clamp(280,500)/8
    final pillBaseH = screenW.clamp(280.0, 500.0) / 8.0;
    final pillH = pillBaseH * scale;

    return Row(
      children: [
        _BackButton(scale: scale),
        SizedBox(width: 10 * scale),
        Expanded(
          child: _HeaderPill(height: pillH, scale: scale),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final btnSize = 44.0 * scale;
    final radius = 12.0 * scale;
    final iconSize = 22.0 * scale;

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
              blurRadius: 6 * scale,
              offset: Offset(0, 3 * scale),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: _SafeAsset(
          path: 'assets/profile/ic_back.png',
          width: iconSize,
          height: iconSize,
          color: const Color(0xFFD0D0D0),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({this.height = 60, required this.scale});
  final double height;
  final double scale;

  @override
  Widget build(BuildContext context) {
    // шрифт — пропорционален высоте плашки, но с ограничителями
    final baseFs = height * 0.42;
    final fs = baseFs.clamp(22.0 * scale, 36.0 * scale);
    final radius = 14.0 * scale;
    final borderW = 3.5 * scale;

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xFF21C7FF), width: borderW),
        boxShadow: [
          BoxShadow(
            color: const Color(0x8021C7FF),
            blurRadius: 18 * scale,
            spreadRadius: 2 * scale,
            offset: Offset(0, 3 * scale),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Локации',
        style: TextStyle(
          color: Colors.white,
          fontSize: fs,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5 * scale,
          height: 1.0,
        ),
      ),
    );
  }
}

// ===================== Список локаций =====================

class _LocationsList extends StatelessWidget {
  const _LocationsList({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final items = List.generate(1, (i) => i + 1);

    return ListView.separated(
      clipBehavior: Clip.none, // не обрезаем тени карточек
      padding: EdgeInsets.only(bottom: 0 * scale),
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(height: 20 * scale),
      itemBuilder: (context, index) {
        final locName = 'Дом, Милый дом';

        return _LocationCard(
          scale: scale,
          title: '$locName (Нажмите, что бы узнать подробнее)',
          onTap: () => Navigator.of(context).pushNamed(
            AppRouter.carSelection,
            arguments: locName,
          ),
          path: 'assets/locations/location_1.png',
          altPath: 'assets/home/promo.jpg',
        );
      },
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.path,
    required this.scale,
    this.altPath,
    this.onTap,
  });

  final String title;
  final String path;
  final String? altPath;
  final VoidCallback? onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final radius = 20.0 * scale;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

    return Material(
      elevation: 12 * scale,
      shadowColor: Colors.black54,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // соотношение сторон карточки
            const aspect = 16 / 10; // ширина : высота = 1.6 : 1
            final height = constraints.maxWidth / aspect;

            final pillRadius = 16.0 * scale;
            final pillHPad = 16.0 * scale;
            final pillVPad = 10.0 * scale;

            final bottomInset = 12.0 * scale;
            final sideInset = 14.0 * scale;

            final pillTextSize = 15.0 * scale;

            return SizedBox(
              height: height,
              width: constraints.maxWidth,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _SafeAsset(
                      path: path,
                      altPath: altPath,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    left: sideInset,
                    right: sideInset,
                    bottom: bottomInset,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: pillHPad,
                        vertical: pillVPad,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC6E7279),
                        borderRadius: BorderRadius.circular(pillRadius),
                      ),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: pillTextSize,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ===================== SafeAsset =====================

class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.altPath,
    this.width,
    this.height,
    this.fit,
    this.color,
  });

  final String path;
  final String? altPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      color: color,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        if (altPath != null) {
          return Image.asset(
            altPath!,
            width: width,
            height: height,
            fit: fit,
            color: color,
            filterQuality: FilterQuality.high,
          );
        }
        return SizedBox(width: width, height: height);
      },
    );
  }
}
