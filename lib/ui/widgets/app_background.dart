import 'package:flutter/material.dart';

/// Универсальный фон с рифлёным паттерном.
/// - patternScale: 1.0 — как есть; 2.0 — тайл в 2 раза мельче; 3.0 — ещё мельче.
/// - patternOpacity: прозрачность паттерна (0..1)
/// - tint: лёгкая подкраска поверх (например, Colors.black.withOpacity(0.08))
class AppBackground extends StatelessWidget {
  final Widget child;

  /// Путь к PNG-паттерну.
  final String patternAsset;

  /// Масштаб тайла: больше — тайл мельче (рекомендуется 1.0–3.0).
  final double patternScale;

  /// Прозрачность паттерна.
  final double patternOpacity;

  /// Опциональный тинт поверх паттерна.
  final Color? tint;

  /// Выравнивание начала «мозаики».
  final Alignment alignment;

  /// Качество фильтра (для пиксель-арта можно поставить [FilterQuality.none]).
  final FilterQuality filterQuality;

  const AppBackground({
    super.key,
    required this.child,
    this.patternAsset = 'assets/images/pattern_bg.png',
    this.patternScale = 2.49,              // ← делаем паттерн мельче «по умолчанию»
    this.patternOpacity = 1.0,
    this.tint,
    this.alignment = Alignment.topLeft,
    this.filterQuality = FilterQuality.high,
  });

  @override
  Widget build(BuildContext context) {
    // Через ExactAssetImage можно задать scale (чем больше — тем мельче тайл).
    final bgImage = Image(
      image: ExactAssetImage(patternAsset, scale: patternScale),
      repeat: ImageRepeat.repeat,
      alignment: alignment,
      fit: BoxFit.none,
      filterQuality: filterQuality,
    );

    Widget bg = bgImage;
    if (patternOpacity != 1.0) {
      bg = Opacity(opacity: patternOpacity.clamp(0.0, 1.0), child: bg);
    }

    return Stack(
      children: [
        Positioned.fill(child: bg),
        if (tint != null) Positioned.fill(child: ColoredBox(color: tint!)),
        Positioned.fill(child: child),
      ],
    );
  }
}
