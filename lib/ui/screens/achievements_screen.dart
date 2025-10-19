import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ───── РУЧКИ ─────
    const k = _AK(
      // Header
      headerHeight: 72,
      headerRadius: 14,
      headerFs: 38,
      headerBorder: 3.0,
      headerGlowBlur: 18,
      headerGlowSpread: 2,
      headerGlow: Color(0xFFE4FF3B),

      // Лист / линия времени
      listPadH: 12,
      listPadTop: 6,
      listPadBottom: 20,
      itemSpacing: 26,
      badgeColW: 128,
      lineWidth: 4,
      lineColor: Color(0x6598A0A6),

      // Бейдж
      badgeSize: 86,
      badgeBorderW: 3.0,
      badgeInnerBorderW: 2.2,
      badgeAuraBlur: 26,
      badgeAuraSpread: 3,
      badgePad: 12,

      // НОВОЕ: «окрашивание» внутреннего диска и блик
      diskTintTop: .28,
      diskTintBottom: .10,
      radialTint: .45,

      // Пилюля
      pillHeight: 52,
      pillRadius: 18,
      pillFs: 24.0,
      pillColor: Color(0xFF6E7279),
      pillShadow: Color(0x80000000),

      // «Тусклая» версия
      dimBadgeBg: Color(0xFF55575B),
      dimPillBg: Color(0xFF6D7075),

      // Цвета бейджей
      c1: Color(0xFF29F28E),
      c2: Color(0xFF35C8FF),
      c3: Color(0xFF6FA3FF),
      c4: Color(0xFFCFE17A),
      c5: Color(0xFFFF5140),
      c6: Color(0xFF7C54FF),
      c7: Color(0xFFFF8A3A),
      c8: Color(0xFF6E6E6E),
    );

    // ── адаптивный нижний отступ (для жестовой панели/кнопок)
    final systemBottom = MediaQuery.of(context).viewPadding.bottom;
    const minBottomReserve = 12.0;
    final adaptiveBottom = systemBottom > 0 ? systemBottom : minBottomReserve;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: AppBackground(
          child: Padding(
            // верх оставляем фикс 8, низ — адаптивный
            padding: EdgeInsets.fromLTRB(10, 8, 10, adaptiveBottom),
            child: Column(
              children: [
                Row(
                  children: const [
                    _BackButton(),
                    SizedBox(width: 10),
                    Expanded(child: _HeaderPill()),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(child: _AchievementsList(k: k)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────── header / back ─────────────────

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0x332D2F33),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))
          ],
        ),
        child: Center(
          child: Image.asset(
            'assets/profile/ic_back.png',
            width: 22,
            height: 22,
            color: const Color(0xFFD0D0D0),
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.arrow_back_rounded, color: Colors.white70, size: 22),
          ),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE4FF3B), width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x80E4FF3B),
              blurRadius: 18,
              spreadRadius: 2,
              offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'Достижения',
        style: TextStyle(
          color: Colors.white,
          fontSize: 38,
          fontWeight: FontWeight.w900,
          letterSpacing: .3,
        ),
      ),
    );
  }
}

// ───────────────── список ─────────────────

class _AchievementsList extends StatelessWidget {
  const _AchievementsList({required this.k});
  final _AK k;

  @override
  Widget build(BuildContext context) {
    final items = <_AchItem>[
      _AchItem('Завод движка',   'assets/achievements/ic_engine.png',  k.c1),
      _AchItem('Приведи друга',  'assets/achievements/ic_friends.png', k.c2),
      _AchItem('Вверх колёсами', 'assets/achievements/ic_flip.png',    k.c3),
      _AchItem('Всё и сразу!',   'assets/achievements/ic_check.png',   k.c4),
      _AchItem('Мармок?',        'assets/achievements/ic_meme.png',    k.c5),
      _AchItem('Время на ветер', 'assets/achievements/ic_wind.png',    k.c6),
      _AchItem('Конь не валялся','assets/achievements/ic_horse.png',   k.c7),
      _AchItem('Скоро...',       'assets/achievements/ic_soon.png',    k.c8, dimmed: true),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final lineLeft = k.listPadH + (k.badgeColW / 2) - (k.lineWidth / 2);

        return Stack(
          children: [
            Positioned.fill(
              left: lineLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  top: k.listPadTop + k.badgeSize / 2,
                  bottom: k.listPadBottom + k.badgeSize / 2,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: k.lineWidth,
                    decoration: BoxDecoration(
                      color: k.lineColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
            ListView.separated(
              padding: EdgeInsets.fromLTRB(
                  k.listPadH, k.listPadTop, k.listPadH, k.listPadBottom),
              itemCount: items.length,
              separatorBuilder: (_, __) => SizedBox(height: k.itemSpacing),
              itemBuilder: (_, i) => _AchievementTile(item: items[i], k: k),
            ),
          ],
        );
      },
    );
  }
}

class _AchItem {
  const _AchItem(this.title, this.iconPath, this.color, {this.dimmed = false});
  final String title;
  final String iconPath;
  final Color color;
  final bool dimmed;
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.item, required this.k});
  final _AchItem item;
  final _AK k;

  @override
  Widget build(BuildContext context) {
    final aura = item.color.withOpacity(item.dimmed ? 0.28 : 0.58);
    final badgeBg = item.dimmed ? k.dimBadgeBg : const Color(0xFF2F3135);
    final pillBg  = item.dimmed ? k.dimPillBg  : k.pillColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: k.badgeColW,
          child: Center(
            child: _Badge(
              size: k.badgeSize,
              outerColor: item.color,
              aura: aura,
              borderW: k.badgeBorderW,
              innerBorderW: k.badgeInnerBorderW,
              pad: k.badgePad,
              bg: badgeBg,
              dimmed: item.dimmed,
              iconPath: item.iconPath,
              diskTintTop: k.diskTintTop,
              diskTintBottom: k.diskTintBottom,
              radialTint: k.radialTint,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: k.pillHeight,
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(k.pillRadius),
              boxShadow: [
                BoxShadow(color: k.pillShadow, blurRadius: 6, offset: const Offset(0, 2))
              ],
            ),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: k.pillFs,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.size,
    required this.outerColor,
    required this.aura,
    required this.borderW,
    required this.innerBorderW,
    required this.pad,
    required this.bg,
    required this.dimmed,
    required this.iconPath,
    required this.diskTintTop,
    required this.diskTintBottom,
    required this.radialTint,
  });

  final double size;
  final Color outerColor, aura, bg;
  final double borderW, innerBorderW, pad;
  final bool dimmed;
  final String iconPath;

  final double diskTintTop;     // 0..1
  final double diskTintBottom;  // 0..1
  final double radialTint;      // 0..1

  @override
  Widget build(BuildContext context) {
    final baseTop    = const Color(0xFF3B3D42);
    final baseBottom = const Color(0xFF2B2D31);
    final tintTop    = Color.alphaBlend(outerColor.withOpacity(diskTintTop), baseTop);
    final tintBottom = Color.alphaBlend(outerColor.withOpacity(diskTintBottom), baseBottom);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Аура
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: aura, blurRadius: 26, spreadRadius: 3)],
          ),
        ),
        // Внешнее кольцо
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: outerColor, width: borderW),
            gradient: RadialGradient(
              colors: [outerColor.withOpacity(.20), Colors.transparent],
              stops: const [0.92, 1.0],
            ),
          ),
        ),
        // Внутренний диск
        Container(
          width: size - borderW * 2,
          height: size - borderW * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: Border.all(color: outerColor.withOpacity(.65), width: innerBorderW),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tintTop, tintBottom],
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2))
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Блик
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.35, -0.35),
                    radius: 0.9,
                    colors: [
                      outerColor.withOpacity(radialTint),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.98],
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              // Иконка
              Padding(
                padding: EdgeInsets.all(pad),
                child: Image.asset(
                  iconPath,
                  color: dimmed ? Colors.black45 : Colors.black54,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.emoji_events_rounded, color: outerColor, size: size * .55),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────── РУЧКИ ─────────────────

class _AK {
  // Header
  final double headerHeight, headerRadius, headerFs, headerBorder, headerGlowBlur, headerGlowSpread;
  final Color headerGlow;

  // List / timeline
  final double listPadH, listPadTop, listPadBottom, itemSpacing;
  final double badgeColW, lineWidth;
  final Color lineColor;

  // Badge
  final double badgeSize, badgeBorderW, badgeInnerBorderW, badgeAuraBlur, badgeAuraSpread, badgePad;

  // NEW: tint control for badge inner disk
  final double diskTintTop, diskTintBottom, radialTint;

  // Pill
  final double pillHeight, pillRadius, pillFs;
  final Color pillColor, pillShadow;

  // Dimmed
  final Color dimBadgeBg, dimPillBg;

  // Colors
  final Color c1, c2, c3, c4, c5, c6, c7, c8;

  const _AK({
    // Header
    required this.headerHeight,
    required this.headerRadius,
    required this.headerFs,
    required this.headerBorder,
    required this.headerGlowBlur,
    required this.headerGlowSpread,
    required this.headerGlow,
    // List / line
    required this.listPadH,
    required this.listPadTop,
    required this.listPadBottom,
    required this.itemSpacing,
    required this.badgeColW,
    required this.lineWidth,
    required this.lineColor,
    // Badge
    required this.badgeSize,
    required this.badgeBorderW,
    required this.badgeInnerBorderW,
    required this.badgeAuraBlur,
    required this.badgeAuraSpread,
    required this.badgePad,
    // NEW
    required this.diskTintTop,
    required this.diskTintBottom,
    required this.radialTint,
    // Pill
    required this.pillHeight,
    required this.pillRadius,
    required this.pillFs,
    required this.pillColor,
    required this.pillShadow,
    // Dimmed
    required this.dimBadgeBg,
    required this.dimPillBg,
    // Colors
    required this.c1,
    required this.c2,
    required this.c3,
    required this.c4,
    required this.c5,
    required this.c6,
    required this.c7,
    required this.c8,
  });
}
