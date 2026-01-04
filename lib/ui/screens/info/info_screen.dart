import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/app_background.dart';

/// Локальный замок ориентации: пока виджет в дереве — строго portraitUp.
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
    _apply(); // зафиксировать сразу
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _apply(); // переустановить при возврате на экран (после pop)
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
    // Оставляем портрет (жёстко)
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // базовый макет рисовали примерно под ~360x720
    final size = MediaQuery.of(context).size;
    final rawW = size.width / 360.0;
    final rawH = size.height / 720.0;
    double s = math.min(rawW, rawH);

    // чтобы не раздувалось на больших экранах и не скукоживалось на мелких
    s = s.clamp(0.8, 1.05);

    // адаптив к жестовой панели / home indicator
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(bottomInset, 12.0 * s);

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            // В иммерсиве панели должны появляться поверх контента — не двигаем лэйаут
            top: false,
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, adaptiveBottom),
              child: Column(
                children: [
                  // Верхняя строка: назад + заголовок
                  Row(
                    children: [
                      _BackButton(scale: s),
                      SizedBox(width: 10 * s),
                      Expanded(child: _HeaderPill(scale: s)),
                    ],
                  ),
                  SizedBox(height: 12 * s),

                  // Контентная панель
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        // Чтоб на планшете не растягивалось на всю вселенную
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _InfoPanel(scale: s),
                      ),
                    ),
                  ),

                  SizedBox(height: 12 * s),

                  // CTA-кнопка
                  _CtaButton(scale: s),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────── header / back ───────────────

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
          color: const Color(0xFF7BFF4F),
          width: 3 * s,
        ),
        boxShadow: [
          // зелёная неоновая подсветка
          BoxShadow(
            color: const Color(0x807BFF4F),
            blurRadius: 14 * s,
            spreadRadius: 1 * s,
            offset: Offset(0, 2 * s),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'О нас',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: 22 * s,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
          height: 1.0,
        ),
      ),
    );
  }
}

// ─────────────── панель с текстом ───────────────

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    return Container(
      padding: EdgeInsets.fromLTRB(14 * s, 12 * s, 14 * s, 14 * s),
      decoration: BoxDecoration(
        color: const Color(0xFF5B6067), // серо-синий как на макете
        borderRadius: BorderRadius.circular(16 * s),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 12 * s,
            offset: Offset(0, 6 * s),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Информация',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.5 * s,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
          SizedBox(height: 10 * s),

          _Paragraph(
            scale: s,
            text:
                '«Самодвижец» — это уникальная платформа, объединяющая виртуальные гонки и реальные RC-машины. '
                'Вы управляете не просто картинкой на экране, а настоящей машинкой, мчащейся по специально созданным трассам!',
          ),

          SizedBox(height: 10 * s),

          _BulletHeader(scale: s, text: 'Как это работает?'),
          _Bullet(
            scale: s,
            text: 'Выбирайте трассу и машину через приложение',
          ),
          _Bullet(
            scale: s,
            text: 'Получайте моментальную видеотрансляцию без задержек',
          ),
          _Bullet(
            scale: s,
            text: 'Проходите миссии, прокачивайтесь и участвуйте в турнирах',
          ),

          SizedBox(height: 10 * s),

          _BulletHeader(scale: s, text: 'Почему это круто?'),
          _Bullet(
            scale: s,
            text: 'Реалистичная физика и управление с учётом инерции и сцепления колёс',
          ),
          _Bullet(
            scale: s,
            text: 'Уникальные тематические трассы: Чернобыль, Завод, Город и другие',
          ),
          _Bullet(
            scale: s,
            text: 'Турниры, рейтинги и достижения с неоновыми наградами',
          ),

          const Spacer(),
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.text, required this.scale});
  final String text;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Text(
      text,
      style: TextStyle(
        color: Colors.white,
        height: 1.25,
        fontSize: 13.5 * s,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _BulletHeader extends StatelessWidget {
  const _BulletHeader({required this.text, required this.scale});
  final String text;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🔧',
          style: TextStyle(
            fontSize: 14 * s,
            height: 1.1,
          ),
        ),
        SizedBox(width: 6 * s),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.5 * s,
              fontWeight: FontWeight.w900,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, required this.scale});
  final String text;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Padding(
      padding: EdgeInsets.only(left: 6 * s, top: 4 * s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14 * s,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white,
                height: 1.2,
                fontSize: 13.5 * s,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────── CTA ───────────────

class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final h = 50 * s;
    final radius = 16 * s;

    return GestureDetector(
      onTap: () {
        // TODO: логика позже (например, открытие внешней ссылки)
      },
      child: Container(
        height: h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7BFF4F),
              Color(0xFF4AFF3B),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x804AFF3B),
              blurRadius: 12 * s,
              spreadRadius: 1 * s,
              offset: Offset(0, 4 * s),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          'Узнать больше',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18 * s,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
