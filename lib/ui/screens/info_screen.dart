import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // адаптив к жестовой панели / home indicator
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = bottomInset > 12 ? bottomInset : 12.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          // В иммерсиве панели должны появляться поверх контента — не двигаем лэйаут
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, 8, 10, adaptiveBottom),
            child: Column(
              children: [
                // Верхняя строка: назад + заголовок
                Row(
                  children: const [
                    _BackButton(),
                    SizedBox(width: 10),
                    Expanded(child: _HeaderPill()),
                  ],
                ),
                const SizedBox(height: 12),

                // Контентная панель
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _InfoPanel(),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // CTA-кнопка
                const _CtaButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────── header / back ───────────────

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
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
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
      height: 54,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF7BFF4F), width: 3),
        boxShadow: const [
          // зелёная неоновая подсветка
          BoxShadow(color: Color(0x807BFF4F), blurRadius: 14, spreadRadius: 1, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'О нас',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ─────────────── панель с текстом ───────────────

class _InfoPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF5B6067), // серо-синий как на макете
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Информация',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),

          const _Paragraph(
            '«Самодвижец» — это уникальная платформа, объединяющая виртуальные гонки и реальные RC-машины. '
            'Вы управляете не просто картинкой на экране, а настоящей машинкой, мчащейся по специально созданным трассам!',
          ),

          const SizedBox(height: 10),

          const _BulletHeader('Как это работает?'),
          const _Bullet('Выбирайте трассу и машину через приложение'),
          const _Bullet('Получайте моментальную видеотрансляцию без задержек'),
          const _Bullet('Проходите миссии, прокачивайтесь и участвуйте в турнирах'),

          const SizedBox(height: 10),

          const _BulletHeader('Почему это круто?'),
          const _Bullet('Реалистичная физика и управление с учётом инерции и сцепления колёс'),
          const _Bullet('Уникальные тематические трассы: Чернобыль, Завод, Город и другие'),
          const _Bullet('Турниры, рейтинги и достижения с неоновыми наградами'),

          const Spacer(),
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        height: 1.25,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _BulletHeader extends StatelessWidget {
  const _BulletHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('🔧', style: TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                height: 1.2,
                fontSize: 13.5,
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
  const _CtaButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: логика позже (например, открытие внешней ссылки)
      },
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7BFF4F), Color(0xFF4AFF3B)],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x804AFF3B), blurRadius: 12, spreadRadius: 1, offset: Offset(0, 4)),
          ],
        ),
        alignment: Alignment.center,
        child: const Text(
          'Узнать больше',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}
