import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final s = (w / 375).clamp(0.9, 1.2); // лёгкий скейл под ширину

    // адаптация под нижнюю жестовую панель / home indicator
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final baseBottom = 12 * s;
    final adaptiveBottom = bottomInset > baseBottom ? bottomInset : baseBottom;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          top: false,      // ← убираем верхний системный отступ
          bottom: false,   // ← низ контролируем вручную
          child: Padding(
            padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, adaptiveBottom),
            child: Column(
              children: [
                // Верхняя строка: назад + заголовок-плашка
                Row(
                  children: [
                    _BackButton(size: 44 * s),
                    SizedBox(width: 10 * s),
                    Expanded(child: _HeaderPill(scale: s)),
                  ],
                ),
                SizedBox(height: 14 * s),

                // Список новостей
                Expanded(child: _NewsList(scale: s)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ───────────────── header / back ───────────────── */

class _BackButton extends StatelessWidget {
  const _BackButton({this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: size,
        height: size,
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
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final h = 64 * scale;
    return Container(
      height: h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(color: const Color(0xFFFF5252), width: 3),
        boxShadow: const [
          // неоновая красная подсветка
          BoxShadow(color: Color(0x80FF5252), blurRadius: 18, spreadRadius: 1, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Новости',
        style: TextStyle(
          color: Colors.white,
          fontSize: 32 * scale, // крупный заголовок как на фигме
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/* ───────────────── список новостей ───────────────── */

class _NewsList extends StatelessWidget {
  const _NewsList({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    // Демо-данные
    final items = <_NewsItem>[
      _NewsItem(
        title: 'Обновление локации!',
        date: '18.07.2025 14:02',
        text:
            'В этой локации теперь доступна битва с боссом, а так же онлайн сражения с игроками!\nКликни, что бы узнать подробнее!',
        image: 'assets/locations/location_1.png',
      ),
      _NewsItem(
        title: 'Добавлена новая локация!',
        date: '17.07.2025 23:12',
        text:
            'Была добавлена новая локация.\nКликни для просмотра подробной информации!',
        image: 'assets/locations/location_1.png',
      ),
    ];

    return ListView.separated(
      // нижний отступ обеспечивает родительский Padding (адаптивный)
      padding: EdgeInsets.only(bottom: 0),
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(height: 16 * scale),
      itemBuilder: (_, i) => _NewsCard(item: items[i], scale: scale),
    );
  }
}

class _NewsItem {
  const _NewsItem({
    required this.title,
    required this.date,
    required this.text,
    required this.image,
  });

  final String title;
  final String date;
  final String text;
  final String image;
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.item, required this.scale});
  final _NewsItem item;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final r = 18 * scale;
    final sidePad = 12 * scale;

    return Container(
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Material(
          color: const Color(0xFF5B6067), // серо-синяя подложка как на макете
          child: InkWell(
            onTap: () {},
            child: Padding(
              padding: EdgeInsets.all(sidePad),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // превью слева
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10 * scale),
                    child: _SafeAsset(
                      path: item.image,
                      width: 110 * scale,
                      height: 110 * scale,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 14 * scale),

                  // текст справа
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22 * scale,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 4 * scale),
                        Text(
                          item.date,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8 * scale),
                        Text(
                          item.text,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14 * scale,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

/* ───────────────── SafeAsset с плейсхолдером ───────────────── */

class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.width,
    this.height,
    this.fit,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        // Аккуратный плейсхолдер без красных ошибок
        return Container(
          width: width,
          height: height,
          color: const Color(0xFF5B6067),
          alignment: Alignment.center,
          child: const Icon(Icons.image, color: Colors.white30, size: 28),
        );
      },
    );
  }
}
