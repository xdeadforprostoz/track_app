import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/app_background.dart';
import '../widgets/coins_topup_dialog.dart'; // ← диалог пополнения

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    // Эталонная ширина PNG из макета
    const designW = 275.0;
    final s = (w / designW);

    // ─── РУЧКИ ───────────────────────────────────────────────────────────────
    const k = _K(
      // Верхний блок
      topHeight: 312,
      imageRadius: 14,

      // Заголовок
      titleLeftFs: 20,
      titleRightFs: 20,
      titleOSize: 30,
      titleShiftLeftX: 40,
      titleShiftRightX: 40,
      titleOShiftX: 40,
      titleOShiftY: 15,

      // Левая панель (контейнер)
      leftW: 330,
      leftTop: 0,
      leftH: 695,

      // ► Радиус панели и рифлёный фон внутри неё
      leftPanelRadius: 20,     // ← закругление панели (в px при designW)
      panelPatternScale: 0.40, // ← масштаб «рифлёнки» (<1 — мельче, >1 — крупнее)
      panelPatternDx: -2.1,     // ← смещение паттерна по X (px, после scale)
      panelPatternDy: -6.5,     // ← смещение паттерна по Y (px, после scale)
      panelTintOpacity: 0.00,  // ← лёгкое затемнение поверх рифлёнки

      // Внутренняя область меню (отступы внутри панели)
      leftMenuPadL: 10,
      leftMenuPadR: 10,
      leftMenuPadT: 80,
      leftMenuPadB: 5,

      // Прозрачность/зазор и размер текста пунктов меню
      leftMenuOpacity: 0.00,
      leftMenuGap: 4,
      leftMenuTextSize: 12,

      // Позиции и размеры пунктов меню (пилюль) — ЛЕВАЯ ПАНЕЛЬ
      // Пилюля 1: «Мерч»
      menu1Top: 52,
      menu1Dx: 0,
      menu1WFactor: 0.85,
      menu1Height: 46,
      menu1TextDx: -10,
      menu1IconDx: -10,
      menu1IconSize: 60,
      menu1IconBox: 35,

      // Пилюля 2: «О Нас»
      menu2Top: 92,
      menu2Dx: 0,
      menu2WFactor: 0.85,
      menu2Height: 46,
      menu2TextDx: -10,
      menu2IconDx: -10,
      menu2IconSize: 60,
      menu2IconBox: 35,

      // Пилюля 3: «Новости»
      menu3Top: 132,
      menu3Dx: 0,
      menu3WFactor: 0.85,
      menu3Height: 46,
      menu3TextDx: -10,
      menu3IconDx: -10,
      menu3IconSize: 60,
      menu3IconBox: 35,

      // Позиция бейджа монет и счёта (раздельно)
      coinDx: 18,
      coinDy: 7,
      coinScoreDx: 10,
      coinScoreDy: 40,

      // Большие круглые кнопки
      bigSizeMax: 124,
      bigGapY: 18,
      bigGapX: 18,

      // Пилюли (нижние две)
      pillsGapY: 20,
      pillHeight: 48,
      pillRadius: 22,
      pillTextSize: 10,
      pillIconSize: 35,
      pillGapX: 12,

      // Сдвиг PNG и ТЕКСТА внутри пилюль (нижний ряд)
      pillLeadersIconDx: -10,
      pillLeadersIconDy: 0,
      pillShopIconDx: -10,
      pillShopIconDy: 0,
      pillLeadersTextDx: -10,
      pillLeadersTextDy: 0,
      pillShopTextDx: -10,
      pillShopTextDy: 0,

      // Низ (VK — центр — TG)
      bottomPad: 10,
      vkSize: 35,
      tgSize: 35,
      centerPillW: 140,
      centerPillH: 30,
      vkOffsetX: 0,
      vkOffsetY: 0,
      tgOffsetX: 0,
      tgOffsetY: 0,
      centerOffsetY: 0,
      // Цвета тинта иконок VK/TG (можно null => как есть)
      vkTint: Color.fromARGB(255, 21, 53, 160),
      tgTint: Color.fromARGB(255, 0, 153, 255),
      vkIconSize: 45,
      tgIconSize: 22,
    );
    // ─────────────────────────────────────────────────────────────────────────

    final topHeight = k.topHeight * s;

    // Анти-overflow для пары больших кнопок:
    final horizPad = 22 * s;
    final available = w - horizPad * 2;
    final btnGap = k.bigGapX * s;
    final bigSize = math.min(k.bigSizeMax * s, (available - btnGap) / 2);

    // Адаптивный нижний отступ под жестовую панель / home indicator
    final systemBottom = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(systemBottom, k.bottomPad * s);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          bottom: false, // низ контролируем сами через adaptiveBottom
          child: Padding(
            padding: EdgeInsets.only(bottom: adaptiveBottom),
            child: Column(
              children: [
                // ===================== ВЕРХНИЙ БЛОК =====================
                Padding(
                  padding: EdgeInsets.fromLTRB(3 * s, 6 * s, 3 * s, 0),
                  child: SizedBox(
                    height: topHeight,
                    width: double.infinity,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Фото локации
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(k.imageRadius * s),
                            child: _SafeAsset(
                              path: 'assets/home/promo.jpg',
                              altPath: 'assets/home/cam_placeholder.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Левая панель (рифлёный фон)
                        Positioned(
                          left: 0,
                          top: k.leftTop * s,
                          width: k.leftW * s,
                          height: k.leftH * s,
                          child: _LeftMetalPanel(scale: s, k: k),
                        ),
                        // Заголовок
                        Positioned(
                          left: 18 * s,
                          top: 6 * s,
                          right: 20 * s,
                          child: _TitleRow(scale: s, k: k),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: k.bigGapY * s),

                // ===================== БОЛЬШИЕ КНОПКИ =====================
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizPad),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _BigNeonPlayButton(size: bigSize, onTap: () {
                        Navigator.of(context).pushNamed('/location_selection');
                      }),
                      SizedBox(width: btnGap),
                      _BigTargetButton(size: bigSize),
                    ],
                  ),
                ),

                SizedBox(height: k.pillsGapY * s),

                // ===================== ПИЛЮЛИ (нижние) =====================
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15 * s),
                  child: Row(
                    children: [
                      _PillButton(
                        text: 'Таблица\nЛидеров',
                        iconPath: 'assets/home/ic_leaders.png',
                        fallbackIcon: Icons.emoji_events_outlined,
                        scale: s,
                        height: k.pillHeight * s,
                        radius: k.pillRadius * s,
                        textSize: k.pillTextSize * s,
                        iconSize: k.pillIconSize * s,
                        allowWrap: true,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        iconDx: k.pillLeadersIconDx * s,
                        iconDy: k.pillLeadersIconDy * s,
                        textDx: k.pillLeadersTextDx * s,
                        textDy: k.pillLeadersTextDy * s,
                        onTap: () => Navigator.of(context).pushNamed('/leaderboard'),
                      ),
                      SizedBox(width: k.pillGapX * s),
                      _PillButton(
                        text: 'Магазин',
                        iconPath: 'assets/home/ic_shop.png',
                        fallbackIcon: Icons.storefront_outlined,
                        scale: s,
                        height: k.pillHeight * s,
                        radius: k.pillRadius * s,
                        textSize: k.pillTextSize * s,
                        iconSize: k.pillIconSize * s,
                        iconDx: k.pillShopIconDx * s,
                        iconDy: k.pillShopIconDy * s,
                        textDx: k.pillShopTextDx * s,
                        textDy: k.pillShopTextDy * s,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // ===================== НИЗ: VK – ПИЛЮЛЯ – TG =====================
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22 * s),
                  child: SizedBox(
                    height: math.max(
                      math.max(k.vkSize, k.tgSize) * s,
                      k.centerPillH * s,
                    ) + 6 * s,
                    child: Stack(
                      children: [
                        // VK
                        Positioned(
                          left: 0 + k.vkOffsetX * s,
                          bottom: 0 + k.vkOffsetY * s,
                          child: _RoundIcon(
                            path: 'assets/home/ic_vk.png',
                            scale: s,
                            size: k.vkSize * s,
                            iconSize: k.vkIconSize * s,
                            tint: k.vkTint,
                          ),
                        ),
                        // Центр (градиент 92E2DE → 6EF953)
                        Align(
                          alignment: Alignment(0, 1 - (k.centerOffsetY * 2) / (k.centerPillH * s)),
                          child: _CenterPill(
                            scale: s,
                            width: k.centerPillW * s,
                            height: k.centerPillH * s,
                          ),
                        ),
                        // TG
                        Positioned(
                          right: 0 + k.tgOffsetX * s,
                          bottom: 0 + k.tgOffsetY * s,
                          child: _RoundIcon(
                            path: 'assets/home/ic_tg.png',
                            scale: s,
                            size: k.tgSize * s,
                            iconSize: k.tgIconSize * s,
                            tint: k.tgTint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────── заголовок «Сам ○ ДвижецЪ» ──────────────────
class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.scale, required this.k});
  final double scale;
  final _K k;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    final leftStyle = TextStyle(
      fontSize: k.titleLeftFs * s,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      letterSpacing: 0.4 * s,
      shadows: const [
        Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
        Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
      ],
    );
    final rightStyle = leftStyle.copyWith(fontSize: k.titleRightFs * s);

    final baseline = math.max(k.titleLeftFs, k.titleRightFs) * s * 0.80;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Transform.translate(
          offset: Offset(k.titleShiftLeftX * s, 0),
          child: Text('Сам ', style: leftStyle),
        ),
        Baseline(
          baseline: baseline + k.titleOShiftY * s,
          baselineType: TextBaseline.alphabetic,
          child: Transform.translate(
            offset: Offset(k.titleOShiftX * s, 0),
            child: _SafeAsset(
              path: 'assets/home/ic_title_o.png',
              width: k.titleOSize * s,
              height: k.titleOSize * s,
              color: Colors.white,
              fallbackIcon: Icons.radio_button_checked,
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(k.titleShiftRightX * s, 0),
          child: Text(' ДвижецЪ', style: rightStyle),
        ),
      ],
    );
  }
}

// ────────────────── левая металлическая панель ──────────────────
class _LeftMetalPanel extends StatelessWidget {
  const _LeftMetalPanel({required this.scale, required this.k});
  final double scale;
  final _K k;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = k.leftPanelRadius * s;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x55202020), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            // Тот же паттерн, что и на общем фоне,
            // но с настраиваемым масштабом и смещением (тайлится, не рвётся)
            Positioned.fill(
              child: _PatternTile(
                scale: k.panelPatternScale,
                dx: k.panelPatternDx * s,
                dy: k.panelPatternDy * s,
              ),
            ),

            // Едва заметный тинт для контраста
            if (k.panelTintOpacity > 0)
              Positioned.fill(
                child: ColoredBox(color: Colors.black.withOpacity(k.panelTintOpacity)),
              ),

            // ==== БЕЙДЖ МОНЕТА (ОТДЕЛЬНО, кликабельно) ====
            Positioned(
              left: k.coinDx * s,
              top: k.coinDy * s,
              child: GestureDetector(
                onTap: () => CoinsTopUpDialog.show(context, scale: s, balance: 102),
                child: _SafeAsset(
                  path: 'assets/home/badge_coin.png',
                  width: 32 * s,
                  height: 32 * s,
                  fallback: const _FakeBadge(),
                ),
              ),
            ),

            // ==== СЧЁТЧИК МОНЕТ (ОТДЕЛЬНО, кликабельно) ====
            Positioned(
              left: k.coinScoreDx * s,
              top: k.coinScoreDy * s,
              child: GestureDetector(
                onTap: () => CoinsTopUpDialog.show(context, scale: s, balance: 102),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6 * s, vertical: 2 * s),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(6 * s),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('102',
                          style: TextStyle(color: Colors.white, fontSize: 12 * s, fontWeight: FontWeight.w700)),
                      SizedBox(width: 2 * s),
                      _SafeAsset(
                        path: 'assets/home/badge_coin.png',
                        width: 16 * s,
                        height: 16 * s,
                        fallback: const _FakeBadge(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Область меню с абсолютным позиционированием элементов
            Positioned(
              left: k.leftMenuPadL * s,
              right: k.leftMenuPadR * s,
              top: k.leftMenuPadT * s,
              bottom: k.leftMenuPadB * s,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxW = constraints.maxWidth;
                  return Stack(
                    children: [
                      // Мерч
                      Positioned(
                        left: k.menu1Dx * s,
                        top: k.menu1Top * s,
                        width: maxW * k.menu1WFactor.clamp(0.5, 1.0),
                        height: k.menu1Height * s,
                        child: _MenuItem(
                          iconPath: 'assets/home/ic_burger.png',
                          fallbackIcon: Icons.menu_rounded,
                          text: 'Мерч',
                          scale: s,
                          k: k,
                          widthPx: maxW * k.menu1WFactor.clamp(0.5, 1.0),
                          heightPx: k.menu1Height * s,
                          textDx: k.menu1TextDx,
                          iconDx: k.menu1IconDx,
                          iconSize: k.menu1IconSize,
                          iconBoxSize: k.menu1IconBox,
                        ),
                      ),
                      // О Нас
                      Positioned(
                        left: k.menu2Dx * s,
                        top: k.menu2Top * s,
                        width: maxW * k.menu2WFactor.clamp(0.5, 1.0),
                        height: k.menu2Height * s,
                        child: _MenuItem(
                          iconPath: 'assets/home/ic_info.png',
                          fallbackIcon: Icons.info_outline_rounded,
                          text: 'О Нас',
                          scale: s,
                          k: k,
                          widthPx: maxW * k.menu2WFactor.clamp(0.5, 1.0),
                          heightPx: k.menu2Height * s,
                          route: '/info',
                          textDx: k.menu2TextDx,
                          iconDx: k.menu2IconDx,
                          iconSize: k.menu2IconSize,
                          iconBoxSize: k.menu2IconBox,
                        ),
                      ),
                      // Новости
                      Positioned(
                        left: k.menu3Dx * s,
                        top: k.menu3Top * s,
                        width: maxW * k.menu3WFactor.clamp(0.5, 1.0),
                        height: k.menu3Height * s,
                        child: _MenuItem(
                          iconPath: 'assets/home/ic_news.png',
                          fallbackIcon: Icons.newspaper_outlined,
                          text: 'Новости',
                          scale: s,
                          k: k,
                          widthPx: maxW * k.menu3WFactor.clamp(0.5, 1.0),
                          heightPx: k.menu3Height * s,
                          route: '/news',
                          textDx: k.menu3TextDx,
                          iconDx: k.menu3IconDx,
                          iconSize: k.menu3IconSize,
                          iconBoxSize: k.menu3IconBox,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.iconPath,
    required this.text,
    required this.fallbackIcon,
    required this.scale,
    required this.k,
    required this.widthPx,
    required this.heightPx,
    this.route,
    this.textDx = 0,
    this.iconDx = 0,
    required this.iconSize,
    required this.iconBoxSize
  });

  final String iconPath;
  final String text;
  final IconData fallbackIcon;
  final double scale;
  final _K k;
  final double widthPx;
  final double heightPx;
  final String? route;

  // Сдвиги внутри пункта левого меню
  final double textDx;
  final double iconDx;

  // Размеры иконки
  final double iconSize;    // PNG
  final double iconBoxSize; // диаметр фонового круга

  @override
  Widget build(BuildContext context) {
    final s = scale;

    // Прозрачность применяется только к цвету фона контейнера
    final double bgAlpha =
        k.leftMenuOpacity < 0 ? 0 : (k.leftMenuOpacity > 1 ? 1 : k.leftMenuOpacity);

    // Привязываем тень к прозрачности фона
    final double shadowOpacity = 0.45 * bgAlpha;
    final List<BoxShadow> shadows = shadowOpacity <= 0
        ? const <BoxShadow>[]
        : [
            BoxShadow(
              color: Colors.black.withOpacity(shadowOpacity),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ];

    final content = Container(
      height: heightPx,
      padding: EdgeInsets.symmetric(horizontal: 10 * s),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2B2E).withOpacity(bgAlpha),
        borderRadius: BorderRadius.circular(12 * s),
        boxShadow: shadows,
      ),
      child: Row(
        children: [
          Transform.translate(
            offset: Offset(iconDx * s, 0),
            child: Container(
              width: iconBoxSize * s,
              height: iconBoxSize * s,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x334D4E53),
              ),
              alignment: Alignment.center,
              child: _SafeAsset(
                path: iconPath,
                width: iconSize * s,
                height: iconSize * s,
                color: Colors.white,
                fallbackIcon: fallbackIcon,
              ),
            ),
          ),
          SizedBox(width: 10 * s),
          Expanded(
            child: Transform.translate(
              offset: Offset(textDx * s, 0),
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: k.leftMenuTextSize * s,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );

    return SizedBox(
      width: widthPx,
      child: InkWell(
        borderRadius: BorderRadius.circular(12 * s),
        onTap: route == null ? null : () => Navigator.of(context).pushNamed(route!),
        child: content,
      ),
    );
  }
}

// ────────────────── большие круглые кнопки (PNG 1:1) ──────────────────
class _BigNeonPlayButton extends StatelessWidget {
  const _BigNeonPlayButton({this.onTap, required this.size});
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: _SafeAsset(
          path: 'assets/home/btn_play.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _BigTargetButton extends StatelessWidget {
  const _BigTargetButton({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: _SafeAsset(
        path: 'assets/home/btn_target.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}

// ────────────────── пилюли и низ ──────────────────
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.text,
    required this.iconPath,
    required this.fallbackIcon,
    required this.scale,
    required this.height,
    required this.radius,
    required this.textSize,
    required this.iconSize,
    this.onTap,
    this.iconDx = 0,
    this.iconDy = 0,
    this.textDx = 0,
    this.textDy = 0,
    this.allowWrap = false,
    this.maxLines = 1,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final String iconPath;
  final IconData fallbackIcon;
  final double scale;
  final double height;
  final double radius;
  final double textSize;
  final double iconSize;
  final VoidCallback? onTap;

  // Ручки для позиционирования PNG-иконки и текста внутри пилюли
  final double iconDx;
  final double iconDy;
  final double textDx;
  final double textDy;

  // Текст в несколько строк
  final bool allowWrap;
  final int maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFF3A3B40),
            borderRadius: BorderRadius.circular(radius),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
          ),
          padding: EdgeInsets.symmetric(horizontal: 14 * s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: Offset(iconDx, iconDy),
                child: _SafeAsset(
                  path: iconPath,
                  width: iconSize,
                  height: iconSize,
                  color: Colors.white,
                  fallbackIcon: fallbackIcon,
                ),
              ),
              SizedBox(width: 8 * s),
              Flexible(
                child: Transform.translate(
                  offset: Offset(textDx, textDy),
                  child: Text(
                    text,
                    style: TextStyle(color: Colors.white, fontSize: textSize, fontWeight: FontWeight.w700),
                    softWrap: allowWrap,
                    maxLines: maxLines,
                    textAlign: textAlign,
                    overflow: allowWrap ? TextOverflow.visible : TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.path,
    this.tint,
    required this.scale,
    required this.size,
    required this.iconSize,
  });

  final String path;
  final Color? tint;
  final double scale;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF3C3D42),
        boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
      ),
      alignment: Alignment.center,
      child: _SafeAsset(
        path: path,
        width: iconSize,
        height: iconSize,
        color: tint,
        fallbackIcon: Icons.image_not_supported_outlined,
      ),
    );
  }
}

class _CenterPill extends StatelessWidget {
  const _CenterPill({this.scale = 1, this.width = 180, this.height = 40});
  final double scale;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/profile'),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          // Градиент: 92E2DE → 6EF953
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF92E2DE), Color(0xFF6EF953)],
          ),
          borderRadius: BorderRadius.circular(20 * s),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
        ),
        alignment: Alignment.center,
        child: Text(
          'Nikname',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 14 * s),
        ),
      ),
    );
  }
}

// ─────────── Паттерн-плитка с масштабом и смещением ───────────
class _PatternTile extends StatelessWidget {
  const _PatternTile({this.scale = 1.0, this.dx = 0.0, this.dy = 0.0});
  final double scale;
  final double dx;
  final double dy;

  @override
  Widget build(BuildContext context) {
    // Делаем смещение и масштаб ДО отрисовки тайлов.
    // repeat гарантирует, что фон не «оторвётся» и не выйдет за границы,
    // а ClipRRect сверху обрежет по радиусу панели.
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topLeft,
        child: Image.asset(
          'assets/images/pattern_bg.png',
          repeat: ImageRepeat.repeat,
          fit: BoxFit.none,
          alignment: Alignment.topLeft,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

// ────────────────── вспомогательные ──────────────────
class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.altPath,
    this.width,
    this.height,
    this.fit,
    this.color,
    this.fallback,
    this.fallbackIcon,
  });

  final String path;
  final String? altPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;
  final Widget? fallback;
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
            errorBuilder: (_, __, ___) {
              if (fallback != null) {
                return SizedBox(width: width, height: height, child: Center(child: fallback));
              }
              if (fallbackIcon != null) {
                return SizedBox(
                  width: width,
                  height: height,
                  child: Icon(fallbackIcon, size: (width ?? height ?? 24) * 0.9, color: color ?? Colors.white),
                );
              }
              return SizedBox(width: width, height: height);
            },
          );
        }
        if (fallback != null) return SizedBox(width: width, height: height, child: Center(child: fallback));
        if (fallbackIcon != null) {
          return SizedBox(
            width: width,
            height: height,
            child: Icon(fallbackIcon, size: (width ?? height ?? 24) * 0.9, color: color ?? Colors.white),
          );
        }
        return SizedBox(width: width, height: height);
      },
    );
  }
}

class _FakeBadge extends StatelessWidget {
  const _FakeBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFFFB300),
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
      ),
      alignment: Alignment.center,
      child: const Text('10', style: TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}

// Компактный набор «ручек»
class _K {
  // Верхний блок
  final double topHeight, imageRadius;

  // Заголовок
  final double titleLeftFs, titleRightFs, titleOSize;
  final double titleShiftLeftX, titleShiftRightX, titleOShiftX, titleOShiftY;

  // Левая панель и общий размер
  final double leftW, leftTop, leftH;

  // ► Радиус и настройки рифлёного паттерна
  final double leftPanelRadius;
  final double panelPatternScale;
  final double panelPatternDx;
  final double panelPatternDy;
  final double panelTintOpacity;

  // Внутренние отступы области меню
  final double leftMenuPadL, leftMenuPadR, leftMenuPadT, leftMenuPadB;

  // Общие настройки меню
  final double leftMenuOpacity, leftMenuGap, leftMenuTextSize;

  // Позиции/размеры трёх пунктов меню
  final double menu1Top, menu1Dx, menu1WFactor, menu1Height;
  final double menu2Top, menu2Dx, menu2WFactor, menu2Height;
  final double menu3Top, menu3Dx, menu3WFactor, menu3Height;

  // Сдвиг текста/иконки и размеры иконки (левая панель)
  final double menu1TextDx, menu2TextDx, menu3TextDx;
  final double menu1IconDx, menu2IconDx, menu3IconDx;
  final double menu1IconSize, menu2IconSize, menu3IconSize; // PNG size
  final double menu1IconBox,  menu2IconBox,  menu3IconBox;  // circle diameter

  // Бейдж монет позиция (раздельно)
  final double coinDx, coinDy;           // значок
  final double coinScoreDx, coinScoreDy; // счётчик

  // Большие кнопки
  final double bigSizeMax, bigGapY, bigGapX;

  // Пилюли (нижние)
  final double pillsGapY, pillHeight, pillRadius, pillTextSize, pillIconSize, pillGapX;

  // Сдвиги иконок/текстов в пилюлях (нижний ряд)
  final double pillLeadersIconDx, pillLeadersIconDy, pillShopIconDx, pillShopIconDy;
  final double pillLeadersTextDx, pillLeadersTextDy, pillShopTextDx, pillShopTextDy;

  // Низ
  final double bottomPad;
  final double vkSize, tgSize, centerPillW, centerPillH;
  final double vkOffsetX, vkOffsetY, tgOffsetX, tgOffsetY, centerOffsetY;
  final Color? vkTint, tgTint;
  final double vkIconSize, tgIconSize;

  const _K({
    // верх
    required this.topHeight,
    required this.imageRadius,
    // заголовок
    required this.titleLeftFs,
    required this.titleRightFs,
    required this.titleOSize,
    required this.titleShiftLeftX,
    required this.titleShiftRightX,
    required this.titleOShiftX,
    required this.titleOShiftY,
    // левая панель
    required this.leftW,
    required this.leftTop,
    required this.leftH,
    // ► радиус и паттерн
    required this.leftPanelRadius,
    required this.panelPatternScale,
    required this.panelPatternDx,
    required this.panelPatternDy,
    required this.panelTintOpacity,
    // область меню
    required this.leftMenuPadL,
    required this.leftMenuPadR,
    required this.leftMenuPadT,
    required this.leftMenuPadB,
    required this.leftMenuOpacity,
    required this.leftMenuGap,
    required this.leftMenuTextSize,
    // пункты меню
    required this.menu1Top,
    required this.menu1Dx,
    required this.menu1WFactor,
    required this.menu1Height,
    required this.menu2Top,
    required this.menu2Dx,
    required this.menu2WFactor,
    required this.menu2Height,
    required this.menu3Top,
    required this.menu3Dx,
    required this.menu3WFactor,
    required this.menu3Height,
    // сдвиги/размеры иконок и текста (левая панель)
    required this.menu1TextDx,
    required this.menu2TextDx,
    required this.menu3TextDx,
    required this.menu1IconDx,
    required this.menu2IconDx,
    required this.menu3IconDx,
    required this.menu1IconSize,
    required this.menu2IconSize,
    required this.menu3IconSize,
    required this.menu1IconBox,
    required this.menu2IconBox,
    required this.menu3IconBox,
    // бейдж (раздельно)
    required this.coinDx,
    required this.coinDy,
    required this.coinScoreDx,
    required this.coinScoreDy,
    // большие кнопки
    required this.bigSizeMax,
    required this.bigGapY,
    required this.bigGapX,
    // пилюли
    required this.pillsGapY,
    required this.pillHeight,
    required this.pillRadius,
    required this.pillTextSize,
    required this.pillIconSize,
    required this.pillGapX,
    // сдвиги иконок/текстов в пилюлях (нижний ряд)
    required this.pillLeadersIconDx,
    required this.pillLeadersIconDy,
    required this.pillShopIconDx,
    required this.pillShopIconDy,
    required this.pillLeadersTextDx,
    required this.pillLeadersTextDy,
    required this.pillShopTextDx,
    required this.pillShopTextDy,
    // низ
    required this.bottomPad,
    required this.vkSize,
    required this.tgSize,
    required this.centerPillW,
    required this.centerPillH,
    required this.vkOffsetX,
    required this.vkOffsetY,
    required this.tgOffsetX,
    required this.tgOffsetY,
    required this.centerOffsetY,
    required this.vkTint,
    required this.tgTint,
    required this.vkIconSize,
    required this.tgIconSize,
  });
}
