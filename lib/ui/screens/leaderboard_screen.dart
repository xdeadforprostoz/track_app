import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = bottomInset > 12 ? bottomInset : 12.0;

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

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, adaptiveBottom),
            child: Column(
              children: [
                const _BackButton(),
                const SizedBox(height: 6),

                _PodiumRow(leaders: top3),
                const SizedBox(height: 12),

                Expanded(
                  child: ListView.separated(
                    clipBehavior: Clip.none, // не обрезаем тень элементов
                    padding: const EdgeInsets.only(top: 0, bottom: 6),
                    itemCount: others.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _LeaderTile(leader: others[i]),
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

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).maybePop(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0x332D2F33),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3)),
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
      ),
    );
  }
}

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

// ───────────────────── ПЬЕДЕСТАЛ ─────────────────────

class _PodiumRow extends StatelessWidget {
  const _PodiumRow({required this.leaders});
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
    final second = leaders.firstWhere((e) => e.place == 2);
    final first = leaders.firstWhere((e) => e.place == 1);
    final third = leaders.firstWhere((e) => e.place == 3);

    return Column(
      children: [
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _CupColumn(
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
        const SizedBox(height: 6),
      ],
    );
  }
}

class _CupColumn extends StatelessWidget {
  const _CupColumn({
    required this.leader,
    required this.ringColor,
    required this.cupColor,
    required this.avatarIcon,
    required this.avatarSize,
    required this.cupSize,
    required this.glowRadius,
    required this.highlightScore,
  });

  final _Leader leader;
  final Color ringColor;
  final Color cupColor;
  final IconData avatarIcon;
  final double avatarSize;
  final double cupSize;
  final double glowRadius;
  final bool highlightScore;

  String _format(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = s.length - i;
      b.write(s[i]);
      if (idx > 1 && idx % 3 == 1) b.write(' ');
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: avatarSize + 28,
          height: avatarSize + 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: ringColor.withAlpha(0x66), blurRadius: glowRadius, spreadRadius: 2),
            ],
          ),
        ),
        Container(
          width: avatarSize + 16,
          height: avatarSize + 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ringColor, width: 3),
            color: const Color(0xFF2B2D30),
          ),
          child: Center(
            child: Icon(avatarIcon, color: Colors.black38, size: avatarSize * 0.75),
          ),
        ),
      ],
    );

    final cup = Icon(Icons.emoji_events_rounded, size: cupSize, color: cupColor);

    final nameStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 18,
      height: 1.0,
    );
    final userStyle = const TextStyle(
      color: Colors.white70,
      fontWeight: FontWeight.w700,
      fontSize: 12,
      height: 1.1,
    );
    final scoreStyle = TextStyle(
      color: highlightScore ? const Color(0xFFFFF04D) : Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 22,
      height: 1.1,
      letterSpacing: 0.3,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.center,
          children: [
            cup,
            Text(
              '${leader.place}',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: cupSize * 0.36,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(leader.name, style: nameStyle, textAlign: TextAlign.center),
        Text(leader.username, style: userStyle, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(_format(leader.score), style: scoreStyle, textAlign: TextAlign.center),
      ],
    );
  }
}

// ───────────────────── СПИСОК ─────────────────────

class _LeaderTile extends StatelessWidget {
  const _LeaderTile({required this.leader});
  final _Leader leader;

  String _format(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = s.length - i;
      b.write(s[i]);
      if (idx > 1 && idx % 3 == 1) b.write(' ');
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return Material(
      color: const Color(0xFF242628),
      elevation: 12, // стабильная тень
      shadowColor: Colors.black54,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SizedBox(
          height: 70,
          child: Row(
            children: [
              // круг с номером
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF35373A),
                  border: Border.all(color: const Color(0xFF1B1C1E), width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${leader.place}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // имя и юзернейм
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leader.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      leader.username,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _format(leader.score),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
