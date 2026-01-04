// car_selection_screen.dart
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/app_background.dart';
import '../control_scheme_selection_screen.dart';

/// Локальная обёртка: пока виджет в дереве — только portraitUp.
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
    _apply(); // фикс сразу
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _apply(); // ещё раз после возврата
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class CarSelectionScreen extends StatelessWidget {
  const CarSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final locationTitle = (routeArg is String && routeArg.isNotEmpty)
        ? routeArg
        : 'Локация "Дом, Милый Дом"';

    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // === адаптивный масштаб (та же логика семьи экранов) ============
    final rawScaleW = w / 275.0;
    final rawScaleH = h / 680.0;
    final baseS = math.min(rawScaleW, rawScaleH);

    // Чуть скромнее (не гигантить бордеры/шрифты)
    double s = baseS * 0.95;
    if (s < 0.7) s = 0.7;
    if (s > 2.1) s = 2.1;
    // ===============================================================

    // нижняя жестовая панель / home-indicator
    final systemBottom = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(systemBottom, 12.0 * s);

    final sidePad = 10.0 * s;
    final topPad = 8.0 * s;

    return _PortraitLock(
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: AppBackground(
            child: Padding(
              padding: EdgeInsets.fromLTRB(sidePad, topPad, sidePad, 0),
              child: Column(
                children: [
                  _TopBarCar(
                    scale: s,
                    screenW: w,
                    title: locationTitle,
                    onBackTap: () => Navigator.of(context).maybePop(),
                  ),
                  SizedBox(height: 10 * s),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: adaptiveBottom),
                      child: _CarsList(scale: s),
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

// ───────────────── HEADER (назад + плашка с названием локации) ─────────────────

class _TopBarCar extends StatelessWidget {
  const _TopBarCar({
    required this.scale,
    required this.screenW,
    required this.title,
    this.onBackTap,
  });

  final double scale;
  final double screenW;
  final String title;
  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    // похожая логика, как на экране локаций
    final pillBaseH = screenW.clamp(280.0, 500.0) / 8.0;
    final pillH = pillBaseH * scale;

    return Row(
      children: [
        _BackButton(scale: scale, onTap: onBackTap),
        SizedBox(width: 10 * scale),
        Expanded(
          child: _HeaderPill(
            text: title,
            height: pillH,
            scale: scale,
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.scale, this.onTap});
  final double scale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final btnSize = 44.0 * scale;
    final radius = 12.0 * scale;
    final iconSize = 22.0 * scale;

    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: onTap,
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
  const _HeaderPill({
    required this.text,
    required this.height,
    required this.scale,
  });

  final String text;
  final double height;
  final double scale;

  @override
  Widget build(BuildContext context) {
    // шрифт адаптивно от высоты
    final baseFs = height * 0.42;
    final fs = baseFs.clamp(20.0 * scale, 34.0 * scale);
    final radius = 12.0 * scale;
    final borderW = 3.0 * scale;

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xFFE4FF3B), width: borderW),
        boxShadow: [
          BoxShadow(
            color: const Color(0x80E4FF3B),
            blurRadius: 12 * scale,
            spreadRadius: 1 * scale,
            offset: Offset(0, 2 * scale),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: fs,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.2 * scale,
          height: 1.0,
        ),
      ),
    );
  }
}

// ───────────────── СПИСОК МАШИН (БЕЗ TCP-ПИНГА) ─────────────────

class _CarsList extends StatelessWidget {
  const _CarsList({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    // Просто описываем известные машинки.
    // Мы НЕ стучимся по TCP тут, чтобы не дудосить борт.
    final data = <_CarData>[
      _CarData(
        title: 'CAR',
        image: 'assets/cars/car_blue.png',
        host: '192.168.0.158',            // UDP host
        port: 52105,                      // UDP port
        url: 'http://192.168.0.158:9081', // MJPEG URL
      ),
    ];

    if (data.isEmpty) {
      return Center(
        child: Text(
          'Нет доступных машин',
          style: TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w700,
            fontSize: 16 * scale,
          ),
        ),
      );
    }

    return ListView.separated(
      clipBehavior: Clip.none,
      padding: EdgeInsets.only(bottom: 8 * scale),
      itemCount: data.length,
      separatorBuilder: (_, __) => SizedBox(height: 12 * scale),
      itemBuilder: (context, i) => _CarTile(
        car: data[i],
        scale: scale,
      ),
    );
  }
}

class _CarData {
  _CarData({
    required this.title,
    required this.image,
    required this.host,
    required this.port,
    required this.url,
    this.eta,
  });

  final String title;
  final String image;
  final String host;
  final int port;
  final String url;
  final String? eta;
}

class _CarTile extends StatelessWidget {
  const _CarTile({required this.car, required this.scale});
  final _CarData car;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final radiusOuter = 16.0 * scale;
    final padAll = 10.0 * scale;

    final previewSize = 78.0 * scale;
    final previewRadiusOuter = 14.0 * scale;
    final previewInnerPad = 6.0 * scale;
    final previewRadiusInner = 10.0 * scale;

    final carTitleFs = 26.0 * scale;
    final carTitleSpacing = 0.4 * scale;

    final metaIconSize = 18.0 * scale;
    final metaGap = 6.0 * scale;
    final metaFs = 14.0 * scale;

    final arrowBoxW = 44.0 * scale;
    final arrowBoxH = 32.0 * scale;
    final arrowBoxR = 10.0 * scale;
    final arrowIconSize = 22.0 * scale;

    return Material(
      color: const Color(0xFF50545A),
      elevation: 10 * scale,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusOuter),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ControlSchemeSelectionScreen(
                defaultUrl: car.url,
                defaultHost: car.host,
                defaultPort: car.port,
              ),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(padAll, padAll, padAll, padAll),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // превью машины
              Container(
                width: previewSize,
                height: previewSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(previewRadiusOuter),
                ),
                padding: EdgeInsets.all(previewInnerPad),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(previewRadiusInner),
                  child: _SafeAsset(
                    path: car.image,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              SizedBox(width: 10 * scale),

              // текстовая часть
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      car.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: carTitleFs,
                        fontWeight: FontWeight.w900,
                        letterSpacing: carTitleSpacing,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: 8 * scale),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SafeAsset(
                          path: 'assets/home/badge_coin.png',
                          width: metaIconSize,
                          height: metaIconSize,
                        ),
                        SizedBox(width: metaGap),
                        Text(
                          '10 / 10 мин.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: metaFs,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(width: 8 * scale),

              // стрелка справа
              Container(
                width: arrowBoxW,
                height: arrowBoxH,
                decoration: BoxDecoration(
                  color: const Color(0x552A2B2E),
                  borderRadius: BorderRadius.circular(arrowBoxR),
                ),
                alignment: Alignment.center,
                child: _SafeAsset(
                  path: 'assets/cars/ic_arrow_green.png',
                  width: arrowIconSize,
                  height: arrowIconSize,
                  color: const Color(0xFF6CE05D),
                  fallbackIcon: Icons.arrow_forward_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────── SafeAsset ─────────────────

class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.altPath,
    this.width,
    this.height,
    this.fit,
    this.color,
    this.fallbackIcon,
  });

  final String path;
  final String? altPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;
  final IconData? fallbackIcon;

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
        if (fallbackIcon != null) {
          return Icon(
            fallbackIcon,
            size: (width ?? height ?? 24) * 0.9,
            color: color ?? Colors.white,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
