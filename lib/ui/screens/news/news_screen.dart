import 'dart:convert';
import 'dart:io';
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

class _PortraitLockState extends State<_PortraitLock> with WidgetsBindingObserver {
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
    // оставляем портрет глобальным дефолтом
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // тот же подход, что на других экранах:
    // базовый макет рисовался под примерно 360x720
    final rawW = w / 360.0;
    final rawH = h / 720.0;
    double s = math.min(rawW, rawH);
    s = s.clamp(0.8, 1.05);

    // адаптация под нижнюю жестовую панель / home indicator
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final baseBottom = 12.0 * s;
    final adaptiveBottom = bottomInset > baseBottom ? bottomInset : baseBottom;

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, adaptiveBottom),
              child: Column(
                children: [
                  // Верхняя строка: назад + заголовок-плашка
                  Row(
                    children: [
                      _BackButton(scale: s),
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
      ),
    );
  }
}

/* ───────────────── header / back ───────────────── */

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
      height: 64 * s,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2E3236),
            Color(0xFF232629),
          ],
        ),
        borderRadius: BorderRadius.circular(14 * s),
        border: Border.all(
          color: const Color(0xFFFF5252),
          width: 3 * s,
        ),
        boxShadow: [
          // неоновая красная подсветка
          BoxShadow(
            color: const Color(0x80FF5252),
            blurRadius: 18 * s,
            spreadRadius: 1 * s,
            offset: Offset(0, 2 * s),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Новости',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: 32 * s, // крупный заголовок
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
          height: 1.0,
        ),
      ),
    );
  }
}

/* ───────────────── backend + список ───────────────── */

class _NewsList extends StatefulWidget {
  const _NewsList({required this.scale});
  final double scale;

  @override
  State<_NewsList> createState() => _NewsListState();
}

class _NewsListState extends State<_NewsList> {
  static const String _baseUrl = 'http://carserver.bitwave.studio';
  static const Duration _timeout = Duration(seconds: 10);

  bool _loading = true;
  List<_NewsItem> _items = const [];
  bool _hadError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _hadError = false;
    });

    try {
      final data = await _tryFetchNews();

      final parsed = _parseNews(data);

      // если сервер вернул пусто — просто будет пустой список
      if (!mounted) return;
      setState(() {
        _items = parsed;
        _loading = false;
      });
    } catch (_) {
      // fallback на демо-данные (чтобы экран не был пустым при сыром бэке)
      if (!mounted) return;
      setState(() {
        _items = _demoItems();
        _loading = false;
        _hadError = true;
      });
    }
  }

  Future<dynamic> _tryFetchNews() async {
    // так как бек "сырой", пробуем несколько распространённых роутов
    final paths = <String>[
      '/api/news',
      '/api/news/list',
      '/api/news/all',
      '/news',
      '/news/list',
    ];

    for (final p in paths) {
      final uri = Uri.parse('$_baseUrl$p');
      final json = await _getJson(uri);
      if (json != null) return json;
    }

    // если нигде не нашли — кидаем исключение
    throw Exception('News endpoint not found');
  }

  Future<dynamic> _getJson(Uri uri) async {
    final client = HttpClient();
    client.connectionTimeout = _timeout;
    try {
      final req = await client.getUrl(uri).timeout(_timeout);
      req.headers.set('Accept', 'application/json');

      // Если у тебя новости требуют авторизацию — позже добавим токен из prefs.
      // Сейчас оставляем без токена, чтобы не ломать публичный доступ.

      final res = await req.close().timeout(_timeout);
      if (res.statusCode != 200) return null;

      final body = await res.transform(utf8.decoder).join();
      if (body.trim().isEmpty) return null;

      try {
        return jsonDecode(body);
      } catch (_) {
        return null;
      }
    } finally {
      client.close(force: true);
    }
  }

  List<_NewsItem> _parseNews(dynamic json) {
    // ожидаем либо List, либо Map{data:[...]} / Map{news:[...]}
    List<dynamic> list = const [];

    if (json is List) {
      list = json;
    } else if (json is Map) {
      final m = json.cast<dynamic, dynamic>();
      final dynamic a = m['data'] ?? m['news'] ?? m['items'] ?? m['result'];
      if (a is List) list = a;
    }

    final items = <_NewsItem>[];
    for (final it in list) {
      if (it is! Map) continue;
      final m = it.cast<dynamic, dynamic>();

      final title = _pickString(m, ['title', 'name', 'header']) ?? 'Новость';
      final text = _pickString(m, ['text', 'body', 'content', 'description']) ?? '';

      // дата может быть: created_at / createdAt / date / timestamp
      final date = _formatDateFromAny(m);

      // картинка может быть: image / img / preview / photo
      final imgRaw = _pickString(m, ['image', 'img', 'preview', 'photo', 'pic']);
      // если сервер отдаёт просто "/images/.."
      final image = (imgRaw != null && imgRaw.trim().isNotEmpty)
          ? imgRaw.trim()
          : 'assets/locations/location_1.png';

      items.add(_NewsItem(
        title: title,
        date: date.isEmpty ? '—' : date,
        text: text,
        image: image,
      ));
    }

    return items;
  }

  String? _pickString(Map<dynamic, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  String _formatDateFromAny(Map<dynamic, dynamic> m) {
    dynamic v = m['created_at'] ?? m['createdAt'] ?? m['date'] ?? m['time'] ?? m['timestamp'];

    // unix seconds
    if (v is int) {
      final dt = DateTime.fromMillisecondsSinceEpoch(v * 1000, isUtc: false);
      return _fmt(dt);
    }
    if (v is num) {
      final dt = DateTime.fromMillisecondsSinceEpoch(v.toInt() * 1000, isUtc: false);
      return _fmt(dt);
    }
    if (v is String) {
      // если это unix в строке
      final n = int.tryParse(v);
      if (n != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(n * 1000, isUtc: false);
        return _fmt(dt);
      }
      // если ISO/SQL
      final dt = DateTime.tryParse(v);
      if (dt != null) return _fmt(dt.toLocal());
      // иначе как есть
      return v;
    }
    return '';
  }

  String _fmt(DateTime dt) {
    String two(int x) => x.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  List<_NewsItem> _demoItems() {
    // твои старые демо-данные (fallback)
    return const <_NewsItem>[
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
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;

    final items = _items;

    // UI не меняем: всегда ListView карточек. При пустом списке — покажем 0 items (пусто).
    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFFFF5252),
      backgroundColor: const Color(0xFF2E3236),
      child: ListView.separated(
        // важно: позволяем теням выходить за границы вьюпорта
        clipBehavior: Clip.none,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: 24 * s,
          top: 2 * s,
        ),
        itemCount: items.length == 0 && _loading ? 2 : items.length,
        separatorBuilder: (_, __) => SizedBox(height: 16 * s),
        itemBuilder: (_, i) {
          // во время загрузки — показываем те же карточки, но с "Загрузка..."
          if (_loading && items.isEmpty) {
            final demo = _demoItems();
            final item = demo[i % demo.length];
            return _NewsCard(
              item: _NewsItem(
                title: 'Загрузка...',
                date: item.date,
                text: item.text,
                image: item.image,
              ),
              scale: s,
            );
          }

          return _NewsCard(item: items[i], scale: s);
        },
      ),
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
    final s = scale;
    final r = 18 * s;
    final sidePad = 12 * s;

    return Material(
      color: const Color(0xFF5B6067),           // фон карточки
      elevation: 12 * s,                        // аппаратная тень (не пропадает при скролле)
      shadowColor: Colors.black54,              // цвет тени
      borderRadius: BorderRadius.circular(r),   // скругление как в дизайне
      clipBehavior: Clip.antiAlias,             // обрезать содержимое по радиусу
      child: InkWell(
        onTap: () {
          // TODO: перейти на подробную новость
        },
        borderRadius: BorderRadius.circular(r),
        child: Padding(
          padding: EdgeInsets.all(sidePad),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // превью слева
              ClipRRect(
                borderRadius: BorderRadius.circular(10 * s),
                child: _SafeAsset(
                  path: item.image,
                  width: 110 * s,
                  height: 110 * s,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 14 * s),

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
                        fontSize: 22 * s,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 4 * s),
                    Text(
                      item.date,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13 * s,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 8 * s),
                    Text(
                      item.text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14 * s,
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

  static const String _baseUrl = 'http://carserver.bitwave.studio';

  bool _looksLikeNetwork(String p) {
    final v = p.trim();
    return v.startsWith('http://') ||
        v.startsWith('https://') ||
        v.startsWith('/images/') ||
        v.startsWith('images/');
  }

  String _toNetworkUrl(String p) {
    final v = p.trim();
    if (v.startsWith('http://') || v.startsWith('https://')) return v;
    if (v.startsWith('/')) return '$_baseUrl$v';
    return '$_baseUrl/$v';
  }

  @override
  Widget build(BuildContext context) {
    final p = path;

    if (_looksLikeNetwork(p)) {
      return Image.network(
        _toNetworkUrl(p),
        width: width,
        height: height,
        fit: fit,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => _placeholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _placeholder();
        },
      );
    }

    return Image.asset(
      p,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF5B6067),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image,
        color: Colors.white30,
        size: 28,
      ),
    );
  }
}
