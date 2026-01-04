import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/app_background.dart';

/// Локальный замок ориентации: строго портрет, пока экран в дереве.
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

/// ======================
/// Backend helper (HTTP)
/// ======================
class _BackendApi {
  static const String baseUrl = 'http://carserver.bitwave.studio';
  static const Duration timeout = Duration(seconds: 10);

  static Future<dynamic> tryGetJson({
    required String? token,
    required int? userId,
    required List<String> paths,
  }) async {
    final uris = <Uri>[];

    for (final p in paths) {
      final u = Uri.parse('$baseUrl$p');
      uris.add(u);

      if (userId != null) {
        uris.add(u.replace(queryParameters: {
          ...u.queryParameters,
          'userId': userId.toString(),
        }));
        uris.add(u.replace(queryParameters: {
          ...u.queryParameters,
          'user_id': userId.toString(),
        }));
      }
    }

    for (final uri in uris) {
      try {
        final data = await _getJson(uri, token: token);
        if (data != null) return data;
      } catch (_) {
        // next
      }
    }
    return null;
  }

  static Future<dynamic> _getJson(Uri uri, {required String? token}) async {
    final client = HttpClient();
    client.connectionTimeout = timeout;

    try {
      final req = await client.getUrl(uri).timeout(timeout);
      req.headers.set('Accept', 'application/json');

      final t = (token ?? '').trim();
      if (t.isNotEmpty) {
        // варианты, т.к. бэкенд может ожидать разное
        req.headers.set('Authorization', 'Bearer $t');
        req.headers.set('X-Auth-Token', t);
      }

      final res = await req.close().timeout(timeout);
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
}

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  // сессия
  String? _token;
  int? _userId;

  // данные
  Set<String> _completedIds = {};
  bool _loading = true;
  String? _error;

  // чтобы биндить аргументы только 1 раз
  bool _bound = false;
  Timer? _poll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_bound) {
      _bound = true;
      _bindArgs(ModalRoute.of(context)?.settings.arguments);
      _initAndLoad();
      _poll = Timer.periodic(const Duration(seconds: 8), (_) {
        _loadAchievements(silent: true);
      });
    }
  }

  void _bindArgs(Object? args) {
    if (args == null) return;

    if (args is String) {
      _token = args.trim();
      return;
    }

    if (args is Map) {
      final m = args.cast<dynamic, dynamic>();

      final token = (m['token'] ??
              m['accessToken'] ??
              m['access_token'] ??
              m['jwt'] ??
              m['authToken'])
          ?.toString();

      int? userId;
      final rawId = m['userId'] ?? m['id'] ?? m['user_id'];
      if (rawId is int) {
        userId = rawId;
      } else if (rawId is String) {
        userId = int.tryParse(rawId);
      }

      if (token != null && token.trim().isNotEmpty) _token = token.trim();
      if (userId != null) _userId = userId;
    }
  }

  Future<void> _initAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    _token ??= prefs.getString('jwt');
    _userId ??= prefs.getInt('userId');

    await _loadAchievements(silent: false);
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _loadAchievements({required bool silent}) async {
    final token = (_token ?? '').trim();

    if (!silent) {
      if (!mounted) return;
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    // если нет ни токена, ни userId — как и раньше (не авторизован)
    if (token.isEmpty && _userId == null) {
      if (!mounted) return;
      setState(() {
        _completedIds = {};
        _loading = false;
        _error = 'Пользователь не авторизован';
      });
      return;
    }

    try {
      // 1) попробуем достать из профиля (если сервер так отдаёт)
      final profileJson = await _BackendApi.tryGetJson(
        token: token,
        userId: _userId,
        paths: const [
          '/api/me',
          '/api/profile',
          '/api/users/me',
          '/me',
          '/profile',
        ],
      );

      // 2) попробуем отдельные эндпоинты по достижениям
      final achJson = await _BackendApi.tryGetJson(
        token: token,
        userId: _userId,
        paths: const [
          '/api/achievements/my',
          '/api/user/achievements',
          '/api/users/achievements',
          '/api/achievements/user',
          '/api/user_achievements',
          '/achievements/my',
          '/user/achievements',
          '/achievements/user',
        ],
      );

      // вытаскиваем выполненные из любого из ответов
      final completed = <String>{};
      completed.addAll(_extractCompleted(profileJson));
      completed.addAll(_extractCompleted(achJson));

      if (!mounted) return;
      setState(() {
        _completedIds = completed;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _completedIds = {};
        _loading = false;
        _error = 'Ошибка загрузки достижений';
      });
    }
  }

  Set<String> _extractCompleted(dynamic json) {
    final out = <String>{};
    if (json == null) return out;

    void addAny(dynamic v) {
      if (v == null) return;

      if (v is String) {
        final s = v.trim();
        if (s.isNotEmpty) out.add(s);
        return;
      }
      if (v is int) {
        out.add(v.toString());
        return;
      }
      if (v is num) {
        out.add(v.toInt().toString());
        return;
      }
      if (v is List) {
        for (final e in v) {
          addAny(e);
        }
        return;
      }
      if (v is Map) {
        final m = v.cast<dynamic, dynamic>();

        // популярные ключи
        final maybeList =
            m['achievements'] ?? m['completed'] ?? m['items'] ?? m['data'] ?? m['result'];
        if (maybeList is List) {
          addAny(maybeList);
        }

        // user_achievements может быть списком map: {achievement_id:1}
        if (v.containsKey('achievement_id')) addAny(m['achievement_id']);
        if (v.containsKey('achievementId')) addAny(m['achievementId']);
        if (v.containsKey('id')) addAny(m['id']);
        if (v.containsKey('name')) addAny(m['name']);

        // иногда всё лежит в user / wallet / etc
        if (m['user'] != null) addAny(m['user']);
        return;
      }
    }

    addAny(json);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    // дизайн-константы (как в твоём файле)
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

      // Подкраска внутреннего диска
      diskTintTop: .28,
      diskTintBottom: .10,
      radialTint: .45,

      // Пилюля
      pillHeight: 52,
      pillRadius: 18,
      pillFs: 24.0,
      pillColor: Color(0xFF6E7279),
      pillShadow: Color(0x80000000),

      // "Тусклые"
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

    // ===== адаптивный масштаб =====
    final size = MediaQuery.of(context).size;
    final rawW = size.width / 360.0;
    final rawH = size.height / 720.0;

    double s = math.min(rawW, rawH) * 0.8;
    s = s.clamp(0.7, 0.95);

    final systemBottom = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(systemBottom, 12.0 * s);

    return _PortraitLock(
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        body: _buildBody(
          context: context,
          k: k,
          scale: s,
          adaptiveBottom: adaptiveBottom,
          completedIds: _completedIds,
          loading: _loading,
          error: _error,
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required _AK k,
    required double scale,
    required double adaptiveBottom,
    required Set<String> completedIds,
    required bool loading,
    required String? error,
  }) {
    final s = scale;

    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: AppBackground(
        child: Padding(
          padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, adaptiveBottom),
          child: Column(
            children: [
              Row(
                children: [
                  _BackButton(scale: s),
                  SizedBox(width: 10 * s),
                  Expanded(child: _HeaderPill(scale: s, k: k)),
                ],
              ),
              SizedBox(height: 12 * s),
              if (loading)
                Padding(
                  padding: EdgeInsets.only(bottom: 8 * s),
                  child: LinearProgressIndicator(
                    minHeight: 3 * s,
                    color: const Color(0xFFE4FF3B),
                    backgroundColor: Colors.black26,
                  ),
                ),
              Expanded(
                child: _AchievementsList(
                  k: k,
                  scale: s,
                  completedIds: completedIds,
                ),
              ),
              if (error != null) ...[
                SizedBox(height: 8 * s),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────── header / back ─────────────────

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
  const _HeaderPill({required this.scale, required this.k});
  final double scale;
  final _AK k;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    return Container(
      height: k.headerHeight * s,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2E3236),
            Color(0xFF232629),
          ],
        ),
        borderRadius: BorderRadius.circular(k.headerRadius * s),
        border: Border.all(
          color: k.headerGlow,
          width: k.headerBorder * s,
        ),
        boxShadow: [
          BoxShadow(
            color: k.headerGlow.withOpacity(0.5),
            blurRadius: k.headerGlowBlur * s,
            spreadRadius: k.headerGlowSpread * s,
            offset: Offset(0, 2 * s),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Достижения',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: k.headerFs * s,
          fontWeight: FontWeight.w900,
          letterSpacing: .3,
        ),
      ),
    );
  }
}

// ───────────────── список ─────────────────

class _AchievementsList extends StatelessWidget {
  const _AchievementsList({
    required this.k,
    required this.scale,
    required this.completedIds,
  });

  final _AK k;
  final double scale;
  final Set<String> completedIds;

  bool _isCompleted(_AchItem item, Set<String> completed) {
    // item.keys содержит возможные идентификаторы с бэка:
    // - строковый id (наш локальный)
    // - числовой id "1..5"
    // - имя "First Login" и т.п.
    for (final key in item.keys) {
      if (completed.contains(key)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;

    // Список визуально НЕ меняем.
    // Но добавили keys для матчинг-сервера (SQL: achievements id=1..5 и names).
    final items = <_AchItem>[
      _AchItem(
        id: 'engine_start',
        keys: const ['engine_start', '1', 'First Login'],
        title: 'Завод движка',
        iconPath: 'assets/achievements/ic_engine.png',
        color: k.c1,
      ),
      _AchItem(
        id: 'invite_friend',
        keys: const ['invite_friend', '2', 'First Order'],
        title: 'Приведи друга',
        iconPath: 'assets/achievements/ic_friends.png',
        color: k.c2,
      ),
      _AchItem(
        id: 'flip_car',
        keys: const ['flip_car', '3', 'Big Spender'],
        title: 'Вверх колёсами',
        iconPath: 'assets/achievements/ic_flip.png',
        color: k.c3,
      ),
      _AchItem(
        id: 'all_at_once',
        keys: const ['all_at_once', '4', 'Level 5'],
        title: 'Всё и сразу!',
        iconPath: 'assets/achievements/ic_check.png',
        color: k.c4,
      ),
      _AchItem(
        id: 'marmok',
        keys: const ['marmok', '5', 'Collector'],
        title: 'Мармок?',
        iconPath: 'assets/achievements/ic_meme.png',
        color: k.c5,
      ),
      _AchItem(
        id: 'waste_time',
        keys: const ['waste_time', '6'],
        title: 'Время на ветер',
        iconPath: 'assets/achievements/ic_wind.png',
        color: k.c6,
      ),
      _AchItem(
        id: 'nothing_done',
        keys: const ['nothing_done', '7'],
        title: 'Конь не валялся',
        iconPath: 'assets/achievements/ic_horse.png',
        color: k.c7,
      ),
      _AchItem(
        id: 'soon',
        keys: const ['soon', '8'],
        title: 'Скоро...',
        iconPath: 'assets/achievements/ic_soon.png',
        color: k.c8,
        alwaysDim: true,
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final lineLeft = k.listPadH * s +
            (k.badgeColW * s) / 2 -
            (k.lineWidth * s) / 2;

        return Stack(
          children: [
            Positioned.fill(
              left: lineLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  top: k.listPadTop * s + (k.badgeSize * s) / 2,
                  bottom: k.listPadBottom * s + (k.badgeSize * s) / 2,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: k.lineWidth * s,
                    decoration: BoxDecoration(
                      color: k.lineColor,
                      borderRadius: BorderRadius.circular(2 * s),
                    ),
                  ),
                ),
              ),
            ),

            ListView.separated(
              padding: EdgeInsets.fromLTRB(
                k.listPadH * s,
                k.listPadTop * s,
                k.listPadH * s,
                k.listPadBottom * s,
              ),
              itemCount: items.length,
              separatorBuilder: (_, __) => SizedBox(height: k.itemSpacing * s),
              itemBuilder: (_, i) {
                final item = items[i];
                final isCompleted = _isCompleted(item, completedIds);

                final dimmed = item.alwaysDim || !isCompleted;
                final bool showQuestion = !isCompleted && !item.alwaysDim;
                final String titleText = showQuestion ? '???' : item.title;

                return _AchievementTile(
                  item: item,
                  k: k,
                  scale: s,
                  dimmed: dimmed,
                  titleText: titleText,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _AchItem {
  const _AchItem({
    required this.id,
    required this.keys,
    required this.title,
    required this.iconPath,
    required this.color,
    this.alwaysDim = false,
  });

  final String id;
  final List<String> keys; // <-- добавлено для матчинг-сервера
  final String title;
  final String iconPath;
  final Color color;
  final bool alwaysDim;
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.item,
    required this.k,
    required this.scale,
    required this.dimmed,
    required this.titleText,
  });

  final _AchItem item;
  final _AK k;
  final double scale;
  final bool dimmed;
  final String titleText;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    final aura = item.color.withOpacity(dimmed ? 0.28 : 0.58);
    final badgeBg = dimmed ? k.dimBadgeBg : const Color(0xFF2F3135);
    final pillBg = dimmed ? k.dimPillBg : k.pillColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: k.badgeColW * s,
          child: Center(
            child: _Badge(
              size: k.badgeSize * s,
              outerColor: item.color,
              aura: aura,
              auraBlur: k.badgeAuraBlur * s,
              auraSpread: k.badgeAuraSpread * s,
              borderW: k.badgeBorderW * s,
              innerBorderW: k.badgeInnerBorderW * s,
              pad: k.badgePad * s,
              bg: badgeBg,
              dimmed: dimmed,
              iconPath: item.iconPath,
              diskTintTop: k.diskTintTop,
              diskTintBottom: k.diskTintBottom,
              radialTint: k.radialTint,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: k.pillHeight * s,
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(k.pillRadius * s),
              boxShadow: [
                BoxShadow(
                  color: k.pillShadow,
                  blurRadius: 6 * s,
                  offset: Offset(0, 2 * s),
                ),
              ],
            ),
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.symmetric(horizontal: 16 * s),
            child: Text(
              titleText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: k.pillFs * s,
                fontWeight: FontWeight.w900,
                height: 1.1,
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
    required this.auraBlur,
    required this.auraSpread,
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
  final Color outerColor;
  final Color aura;
  final double auraBlur;
  final double auraSpread;

  final double borderW;
  final double innerBorderW;
  final double pad;
  final Color bg;
  final bool dimmed;
  final String iconPath;

  final double diskTintTop;
  final double diskTintBottom;
  final double radialTint;

  @override
  Widget build(BuildContext context) {
    final baseTop = const Color(0xFF3B3D42);
    final baseBottom = const Color(0xFF2B2D31);

    final tintTop =
        Color.alphaBlend(outerColor.withOpacity(diskTintTop), baseTop);
    final tintBottom =
        Color.alphaBlend(outerColor.withOpacity(diskTintBottom), baseBottom);

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: aura,
                blurRadius: auraBlur,
                spreadRadius: auraSpread,
              ),
            ],
          ),
        ),
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: outerColor, width: borderW),
            gradient: RadialGradient(
              colors: [
                outerColor.withOpacity(.20),
                Colors.transparent,
              ],
              stops: const [0.92, 1.0],
            ),
          ),
        ),
        Container(
          width: size - borderW * 2,
          height: size - borderW * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: Border.all(
              color: outerColor.withOpacity(.65),
              width: innerBorderW,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tintTop,
                tintBottom,
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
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
              Padding(
                padding: EdgeInsets.all(pad),
                child: Image.asset(
                  iconPath,
                  color: dimmed ? Colors.black45 : Colors.black54,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.emoji_events_rounded,
                    color: outerColor,
                    size: size * .55,
                  ),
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
  final double headerHeight,
      headerRadius,
      headerFs,
      headerBorder,
      headerGlowBlur,
      headerGlowSpread;
  final Color headerGlow;

  final double listPadH, listPadTop, listPadBottom, itemSpacing;
  final double badgeColW, lineWidth;
  final Color lineColor;

  final double badgeSize,
      badgeBorderW,
      badgeInnerBorderW,
      badgeAuraBlur,
      badgeAuraSpread,
      badgePad;

  final double diskTintTop, diskTintBottom, radialTint;

  final double pillHeight, pillRadius, pillFs;
  final Color pillColor, pillShadow;

  final Color dimBadgeBg, dimPillBg;

  final Color c1, c2, c3, c4, c5, c6, c7, c8;

  const _AK({
    required this.headerHeight,
    required this.headerRadius,
    required this.headerFs,
    required this.headerBorder,
    required this.headerGlowBlur,
    required this.headerGlowSpread,
    required this.headerGlow,
    required this.listPadH,
    required this.listPadTop,
    required this.listPadBottom,
    required this.itemSpacing,
    required this.badgeColW,
    required this.lineWidth,
    required this.lineColor,
    required this.badgeSize,
    required this.badgeBorderW,
    required this.badgeInnerBorderW,
    required this.badgeAuraBlur,
    required this.badgeAuraSpread,
    required this.badgePad,
    required this.diskTintTop,
    required this.diskTintBottom,
    required this.radialTint,
    required this.pillHeight,
    required this.pillRadius,
    required this.pillFs,
    required this.pillColor,
    required this.pillShadow,
    required this.dimBadgeBg,
    required this.dimPillBg,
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
