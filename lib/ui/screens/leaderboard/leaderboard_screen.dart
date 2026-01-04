// leaderboard_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/app_background.dart';

/// Локальный замок ориентации: пока виджет в дереве — строго портрет.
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
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // адаптивный масштаб, как на остальных экранах
    final rawScaleW = w / 275.0;
    final rawScaleH = h / 680.0;
    final baseS = math.min(rawScaleW, rawScaleH);

    // чутка прижмём, чтобы не казалось огромным на мелких экранах
    double s = baseS * 0.95;
    if (s < 0.7) s = 0.7;
    if (s > 2.1) s = 2.1;

    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(bottomInset, 12.0 * s);

    // мок данные
    final top3 = const [
      _Leader(name: 'Nickname', username: '@username', score: 12345, place: 2),
      _Leader(name: 'Nickname', username: '@username', score: 12345, place: 1),
      _Leader(name: 'Thrkname', username: '@username', score: 7890, place: 3),
    ];

    final others = const [
      _Leader(name: 'Nuurname', username: '@username', score: 6543, place: 4),
      _Leader(name: 'Nuurname', username: '@username', score: 5432, place: 5),
      _Leader(name: 'Nuurname', username: '@username', score: 5432, place: 6),
      _Leader(name: 'Nuurname', username: '@username', score: 4321, place: 7),
      _Leader(name: 'Nuurname', username: '@username', score: 3210, place: 8),
    ];

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12 * s, 8 * s, 12 * s, adaptiveBottom),
              child: Column(
                children: [
                  _BackButton(scale: s),
                  SizedBox(height: 6 * s),

                  _PodiumRow(scale: s, leaders: top3),
                  SizedBox(height: 12 * s),

                  Expanded(
                    child: ListView.separated(
                      clipBehavior: Clip.none,
                      padding: EdgeInsets.only(top: 0, bottom: 6 * s),
                      itemCount: others.length,
                      separatorBuilder: (_, __) => SizedBox(height: 10 * s),
                      itemBuilder: (_, i) => _LeaderTile(scale: s, leader: others[i]),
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

// ===================== КНОПКА НАЗАД =====================

class _BackButton extends StatelessWidget {
  const _BackButton({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final btnSize = 44.0 * scale;
    final radius = 12.0 * scale;
    final iconSize = 22.0 * scale;

    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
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

// ===================== МОДЕЛЬ ДАННЫХ =====================

class _Leader {
  final String name;
  final String username;
  final int score;
  final int place;
  const _Leader({
    required this.name,
    required this.username,
    required this.score,
    required this.place,
  });
}

// ===================== ПЬЕДЕСТАЛ TOP-3 =====================

class _PodiumRow extends StatelessWidget {
  const _PodiumRow({required this.scale, required this.leaders});
  final double scale;
  final List<_Leader> leaders;

  Color _colorForPlace(int p) {
    switch (p) {
      case 1:
        return const Color(0xFFFFF04D);
      case 2:
        return const Color(0xFF56FF58);
      case 3:
        return const Color(0xFFFF8D3A);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    // у нас есть 1,2,3 места. достаём каждого
    final second = leaders.firstWhere((e) => e.place == 2);
    final first = leaders.firstWhere((e) => e.place == 1);
    final third = leaders.firstWhere((e) => e.place == 3);

    return Column(
      children: [
        SizedBox(height: 2 * scale),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _CupColumn(
                scale: scale,
                leader: second,
                ringColor: _colorForPlace(2),
                cupColor: _colorForPlace(2),
                avatarIcon: Icons.person_rounded,
                avatarSize: 64,
                cupSize: 72,
                glowRadius: 22,
                highlightScore: false,
              ),
            ),
            Expanded(
              child: _CupColumn(
                scale: scale,
                leader: first,
                ringColor: _colorForPlace(1),
                cupColor: _colorForPlace(1),
                avatarIcon: Icons.local_gas_station_rounded,
                avatarSize: 86,
                cupSize: 94,
                glowRadius: 28,
                highlightScore: true,
              ),
            ),
            Expanded(
              child: _CupColumn(
                scale: scale,
                leader: third,
                ringColor: _colorForPlace(3),
                cupColor: _colorForPlace(3),
                avatarIcon: Icons.person_outline_rounded,
                avatarSize: 58,
                cupSize: 70,
                glowRadius: 20,
                highlightScore: false,
              ),
            ),
          ],
        ),
        SizedBox(height: 6 * scale),
      ],
    );
  }
}

class _CupColumn extends StatelessWidget {
  const _CupColumn({
    required this.scale,
    required this.leader,
    required this.ringColor,
    required this.cupColor,
    required this.avatarIcon,
    required this.avatarSize,
    required this.cupSize,
    required this.glowRadius,
    required this.highlightScore,
  });

  final double scale;
  final _Leader leader;
  final Color ringColor;
  final Color cupColor;
  final IconData avatarIcon;
  final double avatarSize; // дизайн-значение в px (будем умножать на scale)
  final double cupSize;
  final double glowRadius;
  final bool highlightScore;

  /// Грубое форматирование очков "12 345"
  String _format(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idxFromEnd = s.length - i;
      b.write(s[i]);
      if (idxFromEnd > 1 && idxFromEnd % 3 == 1) {
        b.write(' ');
      }
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final avSize = avatarSize * scale;
    final avGlow = glowRadius * scale;
    final cupIconSize = cupSize * scale;

    final avatar = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: avSize + 28 * scale,
          height: avSize + 28 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ringColor.withAlpha(0x66),
                blurRadius: avGlow,
                spreadRadius: 2 * scale,
              ),
            ],
          ),
        ),
        Container(
          width: avSize + 16 * scale,
          height: avSize + 16 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ringColor, width: 3 * scale),
            color: const Color(0xFF2B2D30),
          ),
          child: Center(
            child: Icon(
              avatarIcon,
              color: Colors.black38,
              size: avSize * 0.75,
            ),
          ),
        ),
      ],
    );

    final cup = Icon(
      Icons.emoji_events_rounded,
      size: cupIconSize,
      color: cupColor,
    );

    final nameStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 18 * scale,
      height: 1.0,
    );
    final userStyle = TextStyle(
      color: Colors.white70,
      fontWeight: FontWeight.w700,
      fontSize: 12 * scale,
      height: 1.1,
    );
    final scoreStyle = TextStyle(
      color: highlightScore ? const Color(0xFFFFF04D) : Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 22 * scale,
      height: 1.1,
      letterSpacing: 0.3 * scale,
    );

    final placeTextSize = cupIconSize * 0.36;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        SizedBox(height: 4 * scale),

        // кубок с номером внутри
        Stack(
          alignment: Alignment.center,
          children: [
            cup,
            Text(
              '${leader.place}',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: placeTextSize,
                height: 1.0,
              ),
            ),
          ],
        ),

        SizedBox(height: 6 * scale),
        Text(
          leader.name,
          style: nameStyle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          leader.username,
          style: userStyle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 4 * scale),
        Text(
          _format(leader.score),
          style: scoreStyle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ===================== СПИСОК УЧАСТНИКОВ НИЖЕ =====================

class _LeaderTile extends StatelessWidget {
  const _LeaderTile({required this.scale, required this.leader});
  final double scale;
  final _Leader leader;

  String _format(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idxFromEnd = s.length - i;
      b.write(s[i]);
      if (idxFromEnd > 1 && idxFromEnd % 3 == 1) {
        b.write(' ');
      }
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final radius = 16.0 * scale;
    final tileH = 70.0 * scale;
    final padH = 14.0 * scale;

    final circleSize = 36.0 * scale;
    final circleBorder = 2.0 * scale;

    final placeFs = 16.0 * scale;
    final nameFs = 18.0 * scale;
    final usernameFs = 12.0 * scale;
    final scoreFs = 20.0 * scale;

    final gapCircleText = 12.0 * scale;
    final gapNameUser = 2.0 * scale;
    final gapRight = 10.0 * scale;

    return Material(
      color: const Color(0xFF242628),
      elevation: 12 * scale,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: padH),
        child: SizedBox(
          height: tileH,
          child: Row(
            children: [
              // кружок с местом
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF35373A),
                  border: Border.all(
                    color: const Color(0xFF1B1C1E),
                    width: circleBorder,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${leader.place}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: placeFs,
                    height: 1.0,
                  ),
                ),
              ),

              SizedBox(width: gapCircleText),

              // имя и юзер
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leader.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: nameFs,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: gapNameUser),
                    Text(
                      leader.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: usernameFs,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: gapRight),

              // очки
              Text(
                _format(leader.score),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: scoreFs,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
