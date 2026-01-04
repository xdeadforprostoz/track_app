import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/app_background.dart';
import '../../widgets/coins_topup_dialog.dart';
import '../../../services/xp_service.dart';

/// Локальный замок ориентации: пока экран в дереве — строго портрет.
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
    // оставляем портрет глобальным дефолтом на выходе
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Данные профиля (теперь из backend)
class ProfileData {
  final String name;
  final String userUid; // для fallback отображения (если нет publicId)
  final int? publicId; // наш "ID: 1" (id пользователя)
  final int coins;
  final int level;
  final int lastTrackPlace;
  final int xp;
  final int xpToNext;

  ProfileData({
    required this.name,
    required this.userUid,
    required this.publicId,
    required this.coins,
    required this.level,
    required this.lastTrackPlace,
    required this.xp,
    required this.xpToNext,
  });

  factory ProfileData.fromBackend({
    required Map<String, dynamic> json,
    String? fallbackTokenOrLogin,
  }) {
    // Иногда API возвращает { user: {...}, wallet: {...} }
    final userMap = (json['user'] is Map)
        ? (json['user'] as Map).cast<String, dynamic>()
        : json;

    final walletMap = (json['wallet'] is Map)
        ? (json['wallet'] as Map).cast<String, dynamic>()
        : null;

    String? name = _pickString(userMap, [
      'name',
      'nickname',
      'nick',
      'username',
      'login',
    ]);

    final int? publicId = _pickInt(userMap, [
      'id',
      'userId',
      'user_id',
    ]);

    // coins/balance может быть либо в user, либо в wallet
    int coins = _pickInt(userMap, [
          'coins',
          'balance',
          'money',
          'wallet_balance',
          'walletBalance',
        ]) ??
        _pickInt(walletMap ?? const <String, dynamic>{}, [
          'coins',
          'balance',
          'money',
        ]) ??
        0;

    final int level = _pickInt(userMap, [
          'level',
          'lvl',
        ]) ??
        1;

    final int lastTrackPlace = _pickInt(userMap, [
          'lastTrackPlace',
          'last_track_place',
          'last_place',
          'rank',
        ]) ??
        0;

    final int xp = _pickInt(userMap, [
          'xp',
          'exp',
          'experience',
        ]) ??
        0;

    final int xpToNext = xpRequiredForLevel(level);

    final tokenOrLogin = (fallbackTokenOrLogin ?? '').trim();
    final uidFallback = tokenOrLogin.isNotEmpty ? tokenOrLogin : (name ?? 'user');

    return ProfileData(
      name: (name ?? 'Без имени').trim().isEmpty ? 'Без имени' : name!.trim(),
      userUid: uidFallback,
      publicId: publicId,
      coins: coins,
      level: level,
      lastTrackPlace: lastTrackPlace,
      xp: xp,
      xpToNext: xpToNext,
    );
  }

  static String? _pickString(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  static int? _pickInt(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) {
        final n = num.tryParse(v);
        if (n != null) return n.toInt();
      }
    }
    return null;
  }
}

/// ======================
/// Backend helper (HTTP)
/// ======================
class _BackendApi {
  static const String baseUrl = 'http://carserver.bitwave.studio';
  static const Duration timeout = Duration(seconds: 8);

  static Future<Map<String, dynamic>?> tryGetJson({
    required String? token,
    required int? userId,
    required List<String> paths,
  }) async {
    // делаем несколько вариантов uri + query userId (если нужен)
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
        final json = await _getJson(uri, token: token);
        if (json != null) return json;
      } catch (_) {
        // пробуем следующий
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>?> _getJson(Uri uri, {required String? token}) async {
    final client = HttpClient();
    client.connectionTimeout = timeout;
    try {
      final req = await client.getUrl(uri).timeout(timeout);
      req.headers.set('Accept', 'application/json');

      final t = (token ?? '').trim();
      if (t.isNotEmpty) {
        // разные варианты, т.к. бек "сырой"
        req.headers.set('Authorization', 'Bearer $t');
        req.headers.set('X-Auth-Token', t);
      }

      final res = await req.close().timeout(timeout);
      if (res.statusCode != 200) return null;

      final body = await res.transform(utf8.decoder).join();
      if (body.trim().isEmpty) return null;

      final decoded = jsonDecode(body);
      if (decoded is Map) return decoded.cast<String, dynamic>();

      // если вдруг API отдаёт массив, берём первый элемент
      if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
        return (decoded.first as Map).cast<String, dynamic>();
      }
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // Адаптивный коэффициент для профиля (база 360×720)
    final rawW = w / 360.0;
    final rawH = h / 720.0;
    double s = math.min(rawW, rawH);
    s = s.clamp(0.85, 1.15); // мягкие границы

    // нижний safe-area
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = math.max(bottomInset, 12.0 * s);

    // дизайн-константы
    const k = _PK(
      // внешние отступы панели относительно экрана
      outerPadL: 0,
      outerPadR: 0,

      // панель
      panelMaxWidth: 430,
      panelRadius: 22,
      panelPadL: 14,
      panelPadT: 12,
      panelPadR: 14,
      panelPadB: 14,

      // верхние кнопки
      topButtonsGap: 8,
      topBtnSize: 44,

      // аватар
      avatarOuter: 165,
      avatarInner: 146,
      avatarGlowBlur: 20,
      avatarGlowSpread: 2,

      // имя
      nameFs: 28,
      usernameFs: 14,

      // карточки статов
      cardsHeight: 100,
      cardsGap: 8,
      cardRadius: 12,
      cardBorderW: 2,
      levelFlex: 2,
      balanceFlex: 2,
      rankFlex: 2,

      // LEVEL text offset
      levelTextDx: -5,
      levelTextDy: 0,

      // BALANCE
      balCoinDx: 25,
      balCoinDy: 0,
      balCoinSize: 28,

      balCounterDx: -15,
      balCounterDy: 30,
      balCounterPadH: 4,
      balCounterPadV: 2,
      balCounterFs: 12,
      balCounterCoinSize: 14,

      // BALANCE пополнение
      topUpText: 'Пополнить',
      topUpDx: 0,
      topUpDy: 0,
      topUpFs: 9,
      topUpPadH: 5,
      topUpPadV: 4,
      topUpIconSize: 18,
      topUpIconPath: 'assets/profile/ic_topup.png',

      // RANK
      rankNumberFs: 26,
      rankLabelFs: 10,

      rankCrownPath: 'assets/profile/ic_crown.png',
      rankCrownSize: 35,
      rankCrownDx: 0,
      rankCrownDy: 0,

      // блок "СКОРО"
      soonHeight: 140,
    );

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                k.outerPadL * s,
                8 * s,
                k.outerPadR * s,
                adaptiveBottom,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: k.panelMaxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        k.panelPadL * s,
                        k.panelPadT * s,
                        k.panelPadR * s,
                        k.panelPadB * s,
                      ),
                      child: _ProfilePanelLoader(k: k, scale: s),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfilePanelLoader extends StatefulWidget {
  const _ProfilePanelLoader({required this.k, required this.scale});

  final _PK k;
  final double scale;

  @override
  State<_ProfilePanelLoader> createState() => _ProfilePanelLoaderState();
}

class _ProfilePanelLoaderState extends State<_ProfilePanelLoader> {
  ProfileData? _data;
  bool _firstLoading = true;
  String? _error;

  Timer? _poll;

  String? _token;
  int? _userId;
  String? _username;

  bool _boundArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // биндим аргументы один раз (если их передают из login/register/home)
    if (!_boundArgs) {
      _boundArgs = true;
      _bindArgs(ModalRoute.of(context)?.settings.arguments);
      _initAndLoad();
      _poll = Timer.periodic(const Duration(seconds: 6), (_) => _refresh(silent: true));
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
      final username = (m['username'] ??
              m['login'] ??
              m['nick'] ??
              m['nickname'] ??
              m['name'])
          ?.toString();

      int? userId;
      final rawId = m['userId'] ?? m['id'] ?? m['user_id'];
      if (rawId is int) {
        userId = rawId;
      } else if (rawId is String) {
        userId = int.tryParse(rawId);
      }

      if (token != null && token.trim().isNotEmpty) _token = token.trim();
      if (username != null && username.trim().isNotEmpty) _username = username.trim();
      if (userId != null) _userId = userId;
    }
  }

  Future<void> _initAndLoad() async {
    // подтягиваем из SharedPreferences, если аргументы не передали
    final prefs = await SharedPreferences.getInstance();
    _token ??= prefs.getString('jwt');
    _username ??= prefs.getString('username');
    _userId ??= prefs.getInt('userId');

    await _refresh(silent: false);
  }

  Future<void> _refresh({required bool silent}) async {
    final token = (_token ?? '').trim();

    // если токена нет — считаем что не авторизован
    if (token.isEmpty) {
      if (!mounted) return;
      setState(() {
        _firstLoading = false;
        _data = null;
        _error = 'Пользователь не авторизован';
      });
      return;
    }

    if (!silent && _data == null) {
      if (!mounted) return;
      setState(() {
        _firstLoading = true;
        _error = null;
      });
    }

    try {
      // 1) пробуем профиль
      final profileJson = await _BackendApi.tryGetJson(
        token: token,
        userId: _userId,
        paths: const [
          '/api/me',
          '/api/profile',
          '/api/users/me',
          '/api/user',
          '/me',
          '/profile',
          '/user',
        ],
      );

      // 2) пробуем кошелек (если профиль не содержит баланс)
      final walletJson = await _BackendApi.tryGetJson(
        token: token,
        userId: _userId,
        paths: const [
          '/api/wallet',
          '/api/wallet/balance',
          '/api/wallets/me',
          '/wallet',
          '/wallet/balance',
        ],
      );

      // Склеиваем в один json (не меняя UI)
      final merged = <String, dynamic>{};
      if (profileJson != null) merged.addAll(profileJson);
      if (walletJson != null) merged['wallet'] = walletJson;

      if (merged.isEmpty) {
        throw Exception('empty');
      }

      final pd = ProfileData.fromBackend(
        json: merged,
        fallbackTokenOrLogin: _username ?? _token,
      );

      if (!mounted) return;
      setState(() {
        _data = pd;
        _error = null;
        _firstLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _firstLoading = false;
        _error = 'Ошибка загрузки профиля';
      });
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ProfilePanel(
      k: widget.k,
      scale: widget.scale,
      data: _data,
      loading: _firstLoading && _data == null,
      error: _error,
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({
    required this.k,
    required this.scale,
    required this.data,
    required this.loading,
    required this.error,
  });

  final _PK k;
  final double scale;
  final ProfileData? data;
  final bool loading;
  final String? error;

  String _shortUid(String id) {
    if (id.length <= 8) return id;
    return '${id.substring(0, 4)}...${id.substring(id.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;

    final String titleName;
    final String subtitle;

    if (loading) {
      titleName = 'Загрузка...';
      subtitle = '';
    } else if (data != null) {
      titleName = data!.name;
      if (data!.publicId != null) {
        subtitle = 'ID: ${data!.publicId}';
      } else {
        subtitle = '#${_shortUid(data!.userUid)}';
      }
    } else {
      titleName = 'Профиль';
      subtitle = '';
    }

    final level = data?.level ?? 1;
    final coins = data?.coins ?? 0;
    final rank = data?.lastTrackPlace ?? 0;
    final xp = data?.xp ?? 0;
    final xpToNext = data?.xpToNext ?? xpRequiredForLevel(level);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF222426),
        borderRadius: BorderRadius.circular(k.panelRadius * s),
        boxShadow: [
          BoxShadow(
            color: const Color(0x55000000),
            blurRadius: 16 * s,
            offset: Offset(0, 10 * s),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (loading)
            Padding(
              padding: EdgeInsets.only(top: 4 * s, left: 16 * s, right: 16 * s),
              child: LinearProgressIndicator(
                minHeight: 3 * s,
                color: const Color(0xFF5DFF61),
                backgroundColor: Colors.black26,
              ),
            ),

          // ======= Топбар =======
          Padding(
            padding: EdgeInsets.only(top: 2 * s, left: 2 * s, right: 2 * s),
            child: Row(
              children: [
                _RoundIconButton(
                  scale: s,
                  size: k.topBtnSize * s,
                  path: 'assets/profile/ic_back.png',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                _RoundIconButton(
                  scale: s,
                  size: k.topBtnSize * s,
                  path: 'assets/profile/ic_settings.png',
                  onTap: () => Navigator.of(context).pushNamed('/settings'),
                ),
                SizedBox(width: k.topButtonsGap * s),
                _RoundIconButton.icon(
                  scale: s,
                  size: k.topBtnSize * s,
                  icon: Icons.nightlight_round,
                  color: const Color(0xFF5DFF61),
                  onTap: () {},
                ),
                SizedBox(width: k.topButtonsGap * s),
                _RoundIconButton(
                  scale: s,
                  size: k.topBtnSize * s,
                  path: 'assets/profile/ic_translate.png',
                  onTap: () {},
                ),
              ],
            ),
          ),

          SizedBox(height: 12 * s),

          // ======= Аватар =======
          _NeonAvatar(
            outer: k.avatarOuter * s,
            inner: k.avatarInner * s,
            glowBlur: k.avatarGlowBlur * s,
            glowSpread: k.avatarGlowSpread * s,
          ),

          SizedBox(height: 10 * s),
          Text(
            titleName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: k.nameFs * s,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black45,
                  blurRadius: 6 * s,
                  offset: Offset(0, 2 * s),
                ),
              ],
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            SizedBox(height: 2 * s),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: k.usernameFs * s,
                color: Colors.white60,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          SizedBox(height: 14 * s),

          // ======= Три карточки статистики =======
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            child: _CardsRow(
              k: k,
              scale: s,
              level: level,
              coins: coins,
              rank: rank,
              xp: xp,
              xpToNext: xpToNext,
            ),
          ),

          SizedBox(height: 16 * s),

          // ======= Две круглые кнопки =======
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CircleAction(
                scale: s,
                text: 'Достижения',
                path: 'assets/profile/ic_trophy.png',
                onTap: () => Navigator.of(context).pushNamed('/achievements'),
              ),
              _CircleAction(
                scale: s,
                text: 'Редактировать',
                path: 'assets/profile/ic_edit.png',
                onTap: () {},
              ),
            ],
          ),

          SizedBox(height: 16 * s),

          // ======= Последняя активность =======
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            child: Text(
              'Последняя активность',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16 * s,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 8 * s),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            child: Container(
              height: k.soonHeight * s,
              decoration: BoxDecoration(
                color: const Color(0xFF303236),
                borderRadius: BorderRadius.circular(16 * s),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 8 * s,
                    offset: Offset(0, 4 * s),
                  ),
                ],
                border: Border.all(color: Colors.white24, width: 3 * s),
              ),
              child: Center(
                child: Text(
                  'СКОРО',
                  style: TextStyle(
                    color: Colors.white24,
                    fontWeight: FontWeight.w900,
                    fontSize: 44 * s,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),

          if (error != null) ...[
            SizedBox(height: 8 * s),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12 * s),
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 12 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],

          SizedBox(height: 6 * s),
        ],
      ),
    );
  }
}

/// Ряд из трёх карточек (левел / баланс / место).
class _CardsRow extends StatelessWidget {
  const _CardsRow({
    required this.k,
    required this.scale,
    required this.level,
    required this.coins,
    required this.rank,
    required this.xp,
    required this.xpToNext,
  });

  final _PK k;
  final double scale;
  final int level;
  final int coins;
  final int rank;
  final int xp;
  final int xpToNext;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final gap = k.cardsGap * s;
        final cardW = (maxW - gap * 2) / 3.0;
        final cardH = k.cardsHeight * s;

        return Row(
          children: [
            SizedBox(
              width: cardW,
              height: cardH,
              child: _StatCard(
                k: k,
                scale: s,
                height: cardH,
                width: cardW,
                child: _LevelCard(
                  k: k,
                  scale: s,
                  level: level,
                  xp: xp,
                  xpToNext: xpToNext,
                ),
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: cardW,
              height: cardH,
              child: _StatCard(
                k: k,
                scale: s,
                height: cardH,
                width: cardW,
                child: _BalanceCard(k: k, scale: s, balance: coins),
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: cardW,
              height: cardH,
              child: _StatCard(
                k: k,
                scale: s,
                height: cardH,
                width: cardW,
                child: _RankCard(k: k, scale: s, rank: rank),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ───────────────────────── Виджеты внутри карточек ─────────────────────────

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
        // свечение
        Container(
          width: outer + 6,
          height: outer + 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x8036FF00),
                blurRadius: glowBlur,
                spreadRadius: glowSpread,
              ),
            ],
          ),
        ),
        // обводка
        Container(
          width: outer,
          height: outer,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2D2F33),
            border: Border.all(color: const Color(0xFF5DFF61), width: 3),
          ),
        ),
        // внутренняя "иконка бензоколонки"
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
            child: Icon(
              Icons.local_gas_station_rounded,
              size: 64,
              color: Colors.black38,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.k,
    required this.child,
    required this.height,
    required this.width,
    required this.scale,
  });

  final _PK k;
  final Widget child;
  final double height;
  final double width;
  final double scale;

  static const _bg = Color(0xFF2F3135);

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(k.cardRadius * s),
        border: Border.all(
          color: const Color(0xFF5DFF61),
          width: k.cardBorderW * s,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 8 * s,
            offset: Offset(0, 4 * s),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.k,
    required this.scale,
    required this.level,
    required this.xp,
    required this.xpToNext,
  });
  final _PK k;
  final double scale;
  final int level;
  final int xp;
  final int xpToNext;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    final double progress = xpToNext <= 0
        ? 0.0
        : (xp / xpToNext).clamp(0.0, 1.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, 8 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SafeAsset(
                path: 'assets/profile/ic_level.png',
                width: 22 * s,
                height: 22 * s,
                color: const Color(0xFF5DFF61),
              ),
              SizedBox(width: 4 * s),

              // текст "N Level"
              Flexible(
                child: Transform.translate(
                  offset: Offset(k.levelTextDx * s, k.levelTextDy * s),
                  child: Text(
                    '$level Level',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14 * s,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          ClipRRect(
            borderRadius: BorderRadius.circular(6 * s),
            child: SizedBox(
              height: 10 * s,
              child: Stack(
                children: [
                  Container(
                    height: 10 * s,
                    color: const Color(0xFF3B3D42),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress,
                    child: Container(
                      height: 10 * s,
                      decoration: BoxDecoration(
                        color: const Color(0xFF5DFF61),
                        borderRadius: BorderRadius.circular(6 * s),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 4 * s),
          Text(
            'XP: $xp / $xpToNext',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10 * s,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.k,
    required this.scale,
    required this.balance,
  });

  final _PK k;
  final double scale;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    return Padding(
      padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, 8 * s),
      child: Column(
        children: [
          // Монетка + счётчик баланса в ОДНОЙ строке по центру
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SafeAsset(
                  path: 'assets/home/badge_coin.png',
                  width: k.balCoinSize * s,
                  height: k.balCoinSize * s,
                ),
                SizedBox(width: 6 * s),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: k.balCounterPadH * s,
                    vertical: k.balCounterPadV * s,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x73000000),
                    borderRadius: BorderRadius.circular(6 * s),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$balance',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: k.balCounterFs * s,
                        ),
                      ),
                      SizedBox(width: 3 * s),
                      _SafeAsset(
                        path: 'assets/home/badge_coin.png',
                        width: k.balCounterCoinSize * s,
                        height: k.balCounterCoinSize * s,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Кнопка «Пополнить»
          Align(
            alignment: Alignment.bottomCenter,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: GestureDetector(
                onTap: () => CoinsTopUpDialog.show(
                  context,
                  scale: _dialogScale(context),
                  balance: balance,
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: k.topUpPadH * s,
                    vertical: k.topUpPadV * s,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E3A2F),
                    borderRadius: BorderRadius.circular(10 * s),
                    border: Border.all(
                      color: const Color(0xFF5DFF61),
                      width: 1.2 * s,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black45,
                        blurRadius: 4 * s,
                        offset: Offset(0, 2 * s),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SafeAsset(
                        path: k.topUpIconPath,
                        width: k.topUpIconSize * s,
                        height: k.topUpIconSize * s,
                        fallbackIcon: Icons.add_circle_rounded,
                        color: const Color(0xFF5DFF61),
                      ),
                      SizedBox(width: 6 * s),
                      Text(
                        k.topUpText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: k.topUpFs * s,
                        ),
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
  const _RankCard({
    required this.k,
    required this.scale,
    required this.rank,
  });

  final _PK k;
  final double scale;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final rankText = rank <= 0 ? '-' : rank.toString();

    return Padding(
      padding: EdgeInsets.fromLTRB(10 * s, 8 * s, 10 * s, 8 * s),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: Offset(k.rankCrownDx * s, k.rankCrownDy * s),
                child: _SafeAsset(
                  path: k.rankCrownPath,
                  width: k.rankCrownSize * s,
                  height: k.rankCrownSize * s,
                  color: const Color(0xFF5DFF61),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            rankText,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: k.rankNumberFs * s,
              height: 1.0,
            ),
          ),
          Text(
            'Место',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: k.rankLabelFs * s,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.text,
    required this.path,
    this.onTap,
    required this.scale,
  });

  final String text;
  final String path;
  final VoidCallback? onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(60 * s),
          child: Container(
            width: 86 * s,
            height: 86 * s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2D2F33),
              border: Border.all(
                color: const Color(0xFF5DFF61),
                width: 2 * s,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 8 * s,
                  offset: Offset(0, 4 * s),
                ),
              ],
            ),
            child: Center(
              child: _SafeAsset(
                path: path,
                width: 34 * s,
                height: 34 * s,
                color: const Color(0xFF5DFF61),
              ),
            ),
          ),
        ),
        SizedBox(height: 8 * s),
        Text(
          text,
          style: TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w700,
            fontSize: 13 * s,
          ),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.scale,
    required this.path,
    this.onTap,
    this.size = 44,
  })  : icon = null,
        color = null;

  const _RoundIconButton.icon({
    required this.scale,
    required this.icon,
    this.color,
    this.onTap,
    this.size = 44,
  }) : path = null;

  final String? path;
  final IconData? icon;
  final Color? color;
  final double size;
  final double scale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = 12.0 * s;
    final iconSize = 22.0 * s;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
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
          child: path != null
              ? _SafeAsset(
                  path: path!,
                  width: iconSize,
                  height: iconSize,
                  color: color,
                )
              : Icon(
                  icon,
                  color: color ?? Colors.white70,
                  size: iconSize,
                ),
        ),
      ),
    );
  }
}

// безопасная подгрузка png/svg-like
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
          child: Icon(
            fallbackIcon ?? Icons.image_not_supported_outlined,
            color: Colors.white38,
          ),
        );
      },
    );
  }
}

/// Масштаб для диалога пополнения
double _dialogScale(BuildContext context) {
  final w = MediaQuery.of(context).size.width;
  const design = 360.0;
  final s = w / design;
  return s.clamp(0.85, 1.25);
}

/// "ручки" профиля — базовые размеры в дизайн-пикселях
class _PK {
  // Внешние отступы панели от краёв экрана
  final double outerPadL, outerPadR;

  // Панель
  final double panelMaxWidth,
      panelRadius,
      panelPadL,
      panelPadT,
      panelPadR,
      panelPadB;

  // Верхние кнопки
  final double topButtonsGap, topBtnSize;

  // Аватар
  final double avatarOuter,
      avatarInner,
      avatarGlowBlur,
      avatarGlowSpread;

  // Имя
  final double nameFs, usernameFs;

  // Карточки
  final double cardsHeight, cardsGap, cardRadius, cardBorderW;
  final int levelFlex, balanceFlex, rankFlex;

  // Level text offset
  final double levelTextDx, levelTextDy;

  // Balance coin (PNG)
  final double balCoinDx, balCoinDy, balCoinSize;

  // Balance counter window
  final double balCounterDx,
      balCounterDy,
      balCounterPadH,
      balCounterPadV,
      balCounterFs,
      balCounterCoinSize;

  // Top up button
  final String topUpText;
  final double topUpDx,
      topUpDy,
      topUpFs,
      topUpPadH,
      topUpPadV,
      topUpIconSize;
  final String topUpIconPath;

  // Rank (тексты)
  final double rankNumberFs, rankLabelFs;

  // Rank crown
  final String rankCrownPath;
  final double rankCrownSize, rankCrownDx, rankCrownDy;

  // Нижний блок «СКОРО»
  final double soonHeight;

  const _PK({
    required this.outerPadL,
    required this.outerPadR,
    required this.panelMaxWidth,
    required this.panelRadius,
    required this.panelPadL,
    required this.panelPadT,
    required this.panelPadR,
    required this.panelPadB,
    required this.topButtonsGap,
    required this.topBtnSize,
    required this.avatarOuter,
    required this.avatarInner,
    required this.avatarGlowBlur,
    required this.avatarGlowSpread,
    required this.nameFs,
    required this.usernameFs,
    required this.cardsHeight,
    required this.cardsGap,
    required this.cardRadius,
    required this.cardBorderW,
    required this.levelFlex,
    required this.balanceFlex,
    required this.rankFlex,
    required this.levelTextDx,
    required this.levelTextDy,
    required this.balCoinDx,
    required this.balCoinDy,
    required this.balCoinSize,
    required this.balCounterDx,
    required this.balCounterDy,
    required this.balCounterPadH,
    required this.balCounterPadV,
    required this.balCounterFs,
    required this.balCounterCoinSize,
    required this.topUpText,
    required this.topUpDx,
    required this.topUpDy,
    required this.topUpFs,
    required this.topUpPadH,
    required this.topUpPadV,
    required this.topUpIconSize,
    required this.topUpIconPath,
    required this.rankNumberFs,
    required this.rankLabelFs,
    required this.rankCrownPath,
    required this.rankCrownSize,
    required this.rankCrownDx,
    required this.rankCrownDy,
    required this.soonHeight,
  });
}
