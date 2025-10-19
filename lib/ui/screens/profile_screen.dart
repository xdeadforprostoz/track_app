import 'package:flutter/material.dart';
import '../widgets/app_background.dart';
import '../widgets/coins_topup_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Адаптация под нижнюю жестовую панель / системную навигацию
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    const baseBottomPad = 12.0;
    final adaptiveBottom = bottomInset > baseBottomPad ? bottomInset : baseBottomPad;

    // Ручки профиля
    const k = _PK(
      // ВНЕШНИЕ ОТСТУПЫ ЭКРАНА (левая/правая «рамка» панели)
      outerPadL: 0,
      outerPadR: 0,

      // Панель
      panelMaxWidth: 430,
      panelRadius: 22,
      panelPadL: 14,
      panelPadT: 12,
      panelPadR: 14,
      panelPadB: 14,

      // Верхние кнопки
      topButtonsGap: 8,
      topBtnSize: 44,

      // Аватар
      avatarOuter: 165,
      avatarInner: 146,
      avatarGlowBlur: 20, // было 40 — свечение в 2 раза меньше
      avatarGlowSpread: 2,

      // Имя
      nameFs: 28,
      usernameFs: 14,

      // Ряд карточек
      cardsHeight: 120,
      cardsGap: 10,
      cardRadius: 12,
      cardBorderW: 2,
      levelFlex: 2,
      balanceFlex: 2,
      rankFlex: 2,

      // LEVEL — положение текста
      levelTextDx: -5,
      levelTextDy: 0,

      // BALANCE — монетка и счётчик (раздельно)
      balCoinDx: 25,
      balCoinDy: 0,
      balCoinSize: 28,

      balCounterDx: -15,
      balCounterDy: 30,
      balCounterPadH: 4,
      balCounterPadV: 2,
      balCounterFs: 12,
      balCounterCoinSize: 14,

      // BALANCE — кнопка пополнения
      topUpText: 'Пополнить',
      topUpDx: 0,
      topUpDy: 0,
      topUpFs: 9,
      topUpPadH: 5,
      topUpPadV: 4,
      topUpIconSize: 18,
      topUpIconPath: 'assets/profile/ic_topup.png',

      // Rank
      rankNumberFs: 26,
      rankLabelFs: 10,

      // Корона — путь, размер и позиция
      rankCrownPath: 'assets/profile/ic_crown.png',
      rankCrownSize: 45,
      rankCrownDx: 0,
      rankCrownDy: 0,

      // НИЖНИЙ БЛОК «СКОРО»
      soonHeight: 140, // ← регулируемая высота по Y
    );

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          top: false,     // ← убираем верхний системный отступ
          bottom: false,  // низ контролируем вручную
          child: Padding(
            // единый внешний паддинг с адаптацией низа
            padding: EdgeInsets.fromLTRB(k.outerPadL, 8, k.outerPadR, adaptiveBottom),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: k.panelMaxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(k.panelPadL, k.panelPadT, k.panelPadR, k.panelPadB),
                  child: _ProfilePanel(k: k),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({required this.k});
  final _PK k;

  static const panelColor = Color(0xFF222426);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(k.panelRadius),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 16, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Верхняя панель кнопок
          Padding(
            padding: const EdgeInsets.only(top: 2, left: 2, right: 2),
            child: Row(
              children: [
                _RoundIconButton(
                  size: k.topBtnSize,
                  path: 'assets/profile/ic_back.png',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                _RoundIconButton(
                  size: k.topBtnSize,
                  path: 'assets/profile/ic_settings.png',
                  onTap: () => Navigator.of(context).pushNamed('/settings'),
                ),
                SizedBox(width: k.topButtonsGap),
                _RoundIconButton.icon(
                  size: k.topBtnSize,
                  icon: Icons.nightlight_round,
                  color: const Color(0xFF5DFF61),
                  onTap: () {},
                ),
                SizedBox(width: k.topButtonsGap),
                _RoundIconButton(
                  size: k.topBtnSize,
                  path: 'assets/profile/ic_translate.png',
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Аватар со свечением (уменьшено)
          _NeonAvatar(
            outer: k.avatarOuter,
            inner: k.avatarInner,
            glowBlur: k.avatarGlowBlur,
            glowSpread: k.avatarGlowSpread,
          ),

          const SizedBox(height: 10),
          Text(
            'Nickname',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: k.nameFs,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: const [Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 2))],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '@username',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: k.usernameFs, color: Colors.white60, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 14),

          // Три карточки
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                Flexible(
                  flex: k.levelFlex,
                  child: _StatCard(
                    k: k,
                    height: k.cardsHeight,
                    child: _LevelCard(k: k),
                  ),
                ),
                SizedBox(width: k.cardsGap),
                Flexible(
                  flex: k.balanceFlex,
                  child: _StatCard(
                    k: k,
                    height: k.cardsHeight,
                    child: _BalanceCard(k: k),
                  ),
                ),
                SizedBox(width: k.cardsGap),
                Flexible(
                  flex: k.rankFlex,
                  child: _StatCard(
                    k: k,
                    height: k.cardsHeight,
                    child: _RankCard(k: k),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Две круглые кнопки
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CircleAction(
                text: 'Достижения',
                path: 'assets/profile/ic_trophy.png',
                onTap: () => Navigator.of(context).pushNamed('/achievements'),
              ),
              _CircleAction(
                text: 'Редактировать',
                path: 'assets/profile/ic_edit.png',
                onTap: () {},
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              'Последняя активность',
              style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),

          // Заглушка «СКОРО» (регулируемая высота)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              height: k.soonHeight, // ← вот здесь управляем высотой
              decoration: BoxDecoration(
                color: const Color(0xFF303236),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4))],
                border: Border.all(color: Colors.white24, width: 3),
              ),
              child: const Center(
                child: Text(
                  'СКОРО',
                  style: TextStyle(
                    color: Colors.white24,
                    fontWeight: FontWeight.w900,
                    fontSize: 44,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

// ——————————— Виджеты ———————————

class _NeonAvatar extends StatelessWidget {
  const _NeonAvatar({
    required this.outer,
    required this.inner,
    required this.glowBlur,
    required this.glowSpread,
  });

  final double outer;
  final double inner;
  final double glowBlur;
  final double glowSpread;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: outer + 6,
          height: outer + 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: const Color(0x8036FF00), blurRadius: glowBlur, spreadRadius: glowSpread)],
          ),
        ),
        Container(
          width: outer,
          height: outer,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2D2F33),
            border: Border.all(color: const Color(0xFF5DFF61), width: 3),
          ),
        ),
        Container(
          width: inner,
          height: inner,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4A4B50), Color(0xFF2D2F33)],
            ),
          ),
          child: const Center(
            child: Icon(Icons.local_gas_station_rounded, size: 64, color: Colors.black38),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.k, required this.child, required this.height});

  final _PK k;
  final Widget child;
  final double height;

  static const _bg = Color(0xFF2F3135);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(k.cardRadius),
        border: Border.all(color: const Color(0xFF5DFF61), width: k.cardBorderW),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.k});
  final _PK k;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SafeAsset(path: 'assets/profile/ic_level.png', width: 22, height: 22, color: const Color(0xFF5DFF61)),
              const SizedBox(width: 4),
              Transform.translate(
                offset: Offset(k.levelTextDx, k.levelTextDy),
                child: const Text('15 Level',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(height: 10, color: const Color(0xFF3B3D42)),
                Container(
                  height: 10,
                  width: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5DFF61),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.k});
  final _PK k;

  @override
  Widget build(BuildContext context) {
    // Если хочешь — подтяни баланс из своего стейта.
    const currentBalance = 102;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        children: [
          // Монета + счётчик (каждый отдельно управляется)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: Offset(k.balCoinDx, k.balCoinDy),
                child: _SafeAsset(
                  path: 'assets/home/badge_coin.png',
                  width: k.balCoinSize,
                  height: k.balCoinSize,
                ),
              ),
              const SizedBox(width: 4),
              Transform.translate(
                offset: Offset(k.balCounterDx, k.balCounterDy),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: k.balCounterPadH, vertical: k.balCounterPadV),
                  decoration: BoxDecoration(
                    color: const Color(0x73000000),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$currentBalance',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: k.balCounterFs,
                        ),
                      ),
                      const SizedBox(width: 3),
                      _SafeAsset(
                        path: 'assets/home/badge_coin.png',
                        width: k.balCounterCoinSize,
                        height: k.balCounterCoinSize,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          // Кнопка «Пополнить» — ОТКРЫВАЕТ CoinsTopUpDialog
          Align(
            alignment: Alignment.bottomCenter,
            child: Transform.translate(
              offset: Offset(k.topUpDx, k.topUpDy),
              child: GestureDetector(
                onTap: () => CoinsTopUpDialog.show(
                  context,
                  scale: _dialogScale(context),
                  balance: currentBalance,
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: k.topUpPadH, vertical: k.topUpPadV),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E3A2F),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF5DFF61), width: 1.2),
                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SafeAsset(
                        path: k.topUpIconPath,
                        width: k.topUpIconSize,
                        height: k.topUpIconSize,
                        fallbackIcon: Icons.add_circle_rounded,
                        color: const Color(0xFF5DFF61),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        k.topUpText,
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: k.topUpFs),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.k});
  final _PK k;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: Offset(k.rankCrownDx, k.rankCrownDy),
                child: _SafeAsset(
                  path: k.rankCrownPath,
                  width: k.rankCrownSize,
                  height: k.rankCrownSize,
                  color: const Color(0xFF5DFF61),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text('101',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: k.rankNumberFs,
              )),
          Text('Место',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: k.rankLabelFs,
              )),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.text, required this.path, this.onTap});

  final String text;
  final String path;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(60),
          child: Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2D2F33),
              border: Border.all(color: const Color(0xFF5DFF61), width: 2),
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: Center(
              child: _SafeAsset(path: path, width: 34, height: 34, color: const Color(0xFF5DFF61)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.path, this.onTap, this.size = 44})
      : icon = null,
        color = null;

  const _RoundIconButton.icon({required this.icon, this.color, this.onTap, this.size = 44})
      : path = null;

  final String? path;
  final IconData? icon;
  final Color? color;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0x332D2F33),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Center(
          child: path != null
              ? _SafeAsset(path: path!, width: 22, height: 22, color: color)
              : Icon(icon, color: color ?? Colors.white70, size: 22),
        ),
      ),
    );
  }
}

// ———————— безопасная подгрузка PNG —————————

class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.width,
    this.height,
    this.color,
    this.fallbackIcon,
  });

  final String path;
  final double? width;
  final double? height;
  final Color? color;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      color: color,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        return SizedBox(
          width: width,
          height: height,
          child: Icon(fallbackIcon ?? Icons.image_not_supported_outlined, color: Colors.white38),
        );
      },
    );
  }
}

/// Масштаб для диалога, чтобы выглядел одинаково на разных экранах.
double _dialogScale(BuildContext context) {
  final w = MediaQuery.of(context).size.width;
  const design = 360.0; // эталонная ширина
  final s = w / design;
  // легкий кламп, чтобы не пережать слишком маленькие/большие экраны
  return s.clamp(0.85, 1.25);
}

/// «Ручки» профиля
class _PK {
  // Внешние отступы панели от краёв экрана
  final double outerPadL, outerPadR;

  // Панель
  final double panelMaxWidth, panelRadius, panelPadL, panelPadT, panelPadR, panelPadB;

  // Верхние кнопки
  final double topButtonsGap, topBtnSize;

  // Аватар
  final double avatarOuter, avatarInner, avatarGlowBlur, avatarGlowSpread;

  // Имя
  final double nameFs, usernameFs;

  // Карточки
  final double cardsHeight, cardsGap, cardRadius, cardBorderW;
  final int levelFlex, balanceFlex, rankFlex;

  // Level text offset
  final double levelTextDx, levelTextDy;

  // Balance coin icon (PNG)
  final double balCoinDx, balCoinDy, balCoinSize;

  // Balance counter window
  final double balCounterDx, balCounterDy, balCounterPadH, balCounterPadV, balCounterFs, balCounterCoinSize;

  // Top up button
  final String topUpText;
  final double topUpDx, topUpDy, topUpFs, topUpPadH, topUpPadV, topUpIconSize;
  final String topUpIconPath;

  // Rank (тексты)
  final double rankNumberFs, rankLabelFs;

  // Rank crown
  final String rankCrownPath;
  final double rankCrownSize, rankCrownDx, rankCrownDy;

  // Нижний блок «СКОРО»
  final double soonHeight;

  const _PK({
    // Внешние отступы панели
    required this.outerPadL,
    required this.outerPadR,

    // Панель
    required this.panelMaxWidth,
    required this.panelRadius,
    required this.panelPadL,
    required this.panelPadT,
    required this.panelPadR,
    required this.panelPadB,

    // Верхние кнопки
    required this.topButtonsGap,
    required this.topBtnSize,

    // Аватар
    required this.avatarOuter,
    required this.avatarInner,
    required this.avatarGlowBlur,
    required this.avatarGlowSpread,

    // Имя
    required this.nameFs,
    required this.usernameFs,

    // Карточки
    required this.cardsHeight,
    required this.cardsGap,
    required this.cardRadius,
    required this.cardBorderW,
    required this.levelFlex,
    required this.balanceFlex,
    required this.rankFlex,

    // Level
    required this.levelTextDx,
    required this.levelTextDy,

    // Balance coin + counter
    required this.balCoinDx,
    required this.balCoinDy,
    required this.balCoinSize,
    required this.balCounterDx,
    required this.balCounterDy,
    required this.balCounterPadH,
    required this.balCounterPadV,
    required this.balCounterFs,
    required this.balCounterCoinSize,

    // Top up
    required this.topUpText,
    required this.topUpDx,
    required this.topUpDy,
    required this.topUpFs,
    required this.topUpPadH,
    required this.topUpPadV,
    required this.topUpIconSize,
    required this.topUpIconPath,

    // Rank texts
    required this.rankNumberFs,
    required this.rankLabelFs,

    // Rank crown
    required this.rankCrownPath,
    required this.rankCrownSize,
    required this.rankCrownDx,
    required this.rankCrownDy,

    // SOON
    required this.soonHeight,
  });
}
