import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/app_background.dart';
import '../../widgets/coins_topup_dialog.dart';

// ================================================================
//  Backend адаптер (без e).
//  Сервер: http://carserver.bitwave.studio
//
//  ВАЖНО:
//  1) HomeScreen читает token/username/userId из Navigator arguments (Map).
//     Пример (позже добавим в login/register):
//     Navigator.pushReplacementNamed(context, '/home', arguments: {
//       'token': token,
//       'username': username,
//       'userId': userId,
//     });
//  2) Бэкенд "сырой", поэтому ниже есть список fallback-эндпоинтов.
//     Если у тебя в сервере другие пути — просто замени списки paths в _fetch().
// ================================================================

class _BackendHomeData {
  final int balance;
  final String nickname;
  const _BackendHomeData({required this.balance, required this.nickname});
}

class _BackendHomeController {
  _BackendHomeController._();
  static final _BackendHomeController instance = _BackendHomeController._();

  static const String _baseUrl = 'http://carserver.bitwave.studio';
  static const Duration _timeout = Duration(seconds: 8);

  final _streamController = StreamController<_BackendHomeData>.broadcast();
  _BackendHomeData _value = const _BackendHomeData(
    balance: 0,
    nickname: 'Nikname',
  );
  Stream<_BackendHomeData> get stream => _streamController.stream;
  _BackendHomeData get value => _value;

  String? _token;
  int? _userId;
  String? _username;
  bool _refreshing = false;

  void setSession({String? token, int? userId, String? username}) {
    if (token != null && token.trim().isNotEmpty) _token = token.trim();
    if (userId != null) _userId = userId;
    if (username != null && username.trim().isNotEmpty) {
      _username = username.trim();
    }
    _emitLocalFallback();
  }

  void bindArgs(Object? args) {
    if (args == null) return;

    if (args is String) {
      setSession(token: args);
      return;
    }

    if (args is Map) {
      final m = args.cast<dynamic, dynamic>();

      final token =
          (m['token'] ??
                  m['accessToken'] ??
                  m['access_token'] ??
                  m['jwt'] ??
                  m['authToken'])
              ?.toString();
      final username =
          (m['username'] ??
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

      setSession(token: token, userId: userId, username: username);
    }
  }

  void _emitLocalFallback() {
    final nick =
        (_username != null && _username!.trim().isNotEmpty)
            ? _username!.trim()
            : _value.nickname;
    _value = _BackendHomeData(balance: _value.balance, nickname: nick);
    _streamController.add(_value);
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final fetched = await _fetch();
      _value = fetched;
      _streamController.add(_value);
    } finally {
      _refreshing = false;
    }
  }

  Future<_BackendHomeData> _fetch() async {
    String nickname =
        (_username != null && _username!.trim().isNotEmpty)
            ? _username!.trim()
            : _value.nickname;
    int balance = _value.balance;

    final profileJson = await _tryGetJson([
      '/api/me',
      '/api/user',
      '/api/users/me',
      '/api/profile',
      '/me',
      '/user',
      '/profile',
    ]);

    if (profileJson != null) {
      final nick = _extractNickname(profileJson);
      final bal = _extractBalance(profileJson);
      if (nick != null) nickname = nick;
      if (bal != null) balance = bal;
    }

    if (balance == 0) {
      final walletJson = await _tryGetJson([
        '/api/wallet',
        '/api/wallet/balance',
        '/api/wallets/me',
        '/wallet',
        '/wallet/balance',
      ]);
      if (walletJson != null) {
        final bal = _extractBalance(walletJson);
        if (bal != null) balance = bal;
      }
    }

    if (nickname.trim().isEmpty) nickname = 'Nikname';
    return _BackendHomeData(balance: balance, nickname: nickname);
  }

  String? _extractNickname(dynamic json) {
    dynamic v = json;
    if (v is List && v.isNotEmpty) v = v.first;
    if (v is Map) {
      final map = v.cast<dynamic, dynamic>();
      final nestedUser =
          (map['user'] is Map)
              ? (map['user'] as Map).cast<dynamic, dynamic>()
              : null;
      final candidates = [
        map['nickname'],
        map['nick'],
        map['username'],
        map['login'],
        map['name'],
        nestedUser?['nickname'],
        nestedUser?['username'],
        nestedUser?['login'],
        nestedUser?['name'],
      ];
      for (final c in candidates) {
        if (c is String && c.trim().isNotEmpty) return c.trim();
      }
    }
    return null;
  }

  int? _extractBalance(dynamic json) {
    dynamic v = json;
    if (v is List && v.isNotEmpty) v = v.first;
    if (v is Map) {
      final map = v.cast<dynamic, dynamic>();
      final nestedWallet =
          (map['wallet'] is Map)
              ? (map['wallet'] as Map).cast<dynamic, dynamic>()
              : null;
      final nestedUser =
          (map['user'] is Map)
              ? (map['user'] as Map).cast<dynamic, dynamic>()
              : null;
      final candidates = [
        map['coins'],
        map['balance'],
        map['money'],
        map['wallet_balance'],
        map['walletBalance'],
        nestedWallet?['balance'],
        nestedWallet?['coins'],
        nestedUser?['coins'],
        nestedUser?['balance'],
      ];
      for (final c in candidates) {
        if (c is int) return c;
        if (c is num) return c.toInt();
        if (c is String) {
          final n = num.tryParse(c);
          if (n != null) return n.toInt();
        }
      }
    }
    return null;
  }

  Future<dynamic> _tryGetJson(List<String> paths) async {
    final uris = <Uri>[];
    for (final p in paths) {
      final base = Uri.parse('$_baseUrl$p');
      uris.add(base);
      if (_userId != null) {
        uris.add(
          base.replace(
            queryParameters: {
              ...base.queryParameters,
              'userId': _userId.toString(),
            },
          ),
        );
        uris.add(
          base.replace(
            queryParameters: {
              ...base.queryParameters,
              'user_id': _userId.toString(),
            },
          ),
        );
      }
    }

    for (final uri in uris) {
      try {
        final data = await _getJson(uri);
        if (data != null) return data;
      } catch (_) {
        // next
      }
    }
    return null;
  }

  Future<dynamic> _getJson(Uri uri) async {
    final client = HttpClient();
    client.connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(uri).timeout(_timeout);
      request.headers.set('Accept', 'application/json');
      if (_token != null && _token!.trim().isNotEmpty) {
        request.headers.set('Authorization', 'Bearer ${_token!.trim()}');
        request.headers.set('X-Auth-Token', _token!.trim());
      }

      final response = await request.close().timeout(_timeout);
      if (response.statusCode != 200) return null;

      final body = await response.transform(utf8.decoder).join();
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

/// Локальная обёртка: пока виджет в дереве — разрешён только portraitUp.
class _PortraitLock extends StatefulWidget {
  final Widget child;
  const _PortraitLock({required this.child});

  @override
  State<_PortraitLock> createState() => _PortraitLockState();
}

class _PortraitLockState extends State<_PortraitLock>
    with WidgetsBindingObserver {
  Future<void> _apply() => SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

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
    if (state == AppLifecycleState.resumed) {
      _apply();
    }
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _poll;
  bool _bound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Забираем session из arguments один раз, и запускаем подтягивание профиля/баланса.
    if (!_bound) {
      _bound = true;
      _BackendHomeController.instance.bindArgs(
        ModalRoute.of(context)?.settings.arguments,
      );
      _BackendHomeController.instance.refresh();
      _poll = Timer.periodic(const Duration(seconds: 6), (_) {
        _BackendHomeController.instance.refresh();
      });
    } else {
      // Если вдруг аргументы обновились (редко, но пусть будет).
      _BackendHomeController.instance.bindArgs(
        ModalRoute.of(context)?.settings.arguments,
      );
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final w = size.width;
    final h = size.height;
    final systemBottom = mq.viewPadding.bottom;

    // === АДАПТИВНЫЙ СКЕЙЛ + защита от переполнения по высоте =========
    final rawScaleW = w / 275.0;
    final rawScaleH = h / 680.0;
    double s0 = math.min(rawScaleW, rawScaleH) * 1.2;

    if (s0 < 0.7) s0 = 0.7;
    if (s0 > 2.1) s0 = 2.1;

    const designContentHeight = 600.0; // было 580
    final usableH = h - systemBottom;
    final maxAllowedS = usableH / designContentHeight;

    double s = s0;
    if (maxAllowedS < s) {
      s = maxAllowedS;
    }
    if (s < 0.6) s = 0.6;
    // =================================================================

    final k = _K(s);

    return _PortraitLock(
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: AppBackground(
            child: Center(
              child: SizedBox(
                width: k.designW * s,
                height: k.designH * s,
                child: Stack(
                  children: [
                    // ================== левая панель ==================
                    Positioned(
                      left: 0,
                      top: k.leftPanelTop * s,
                      width: k.leftPanelW * s,
                      height: k.leftPanelH * s,
                      child: _LeftMetalPanel(scale: s, k: k),
                    ),

                    // ================== центральная плашка ==================
                    Positioned(
                      left: (k.designW * s - k.centerPillW * s) / 2,
                      top: k.centerPillTop * s,
                      child: _CenterPill(
                        scale: s,
                        width: k.centerPillW * s,
                        height: k.centerPillH * s,
                      ),
                    ),

                    // ================== PLAY кнопка ==================
                    Positioned(
                      right: 0,
                      top: k.playBtnTop * s,
                      width: k.playBtnW * s,
                      height: k.playBtnH * s,
                      child: _PlayButton(scale: s, k: k),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────── правая кнопка PLAY ──────────────────
class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.scale, required this.k});
  final double scale;
  final _K k;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = k.playBtnRadius * s;

    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/location_selection'),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55202020),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            children: [
              // фон
              Positioned.fill(
                child: _PatternTile(
                  scale: k.playPatternScale,
                  dx: k.playPatternDx * s,
                  dy: k.playPatternDy * s,
                ),
              ),

              // затемнение
              if (k.playTintOpacity > 0)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withOpacity(k.playTintOpacity),
                  ),
                ),

              // надпись
              Center(child: _HomeTitle(scale: s, k: k)),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────── заголовок "Само ДвижецЪ" (как на макете) ─────────
class _HomeTitle extends StatelessWidget {
  const _HomeTitle({required this.scale, required this.k});
  final double scale;
  final _K k;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    final leftStyle = TextStyle(
      fontFamily: 'RoadRage',
      fontSize: k.titleFontSize * s,
      color: Colors.white,
      height: 1,
    );

    final rightStyle = TextStyle(
      fontFamily: 'RoadRage',
      fontSize: k.titleFontSize * s,
      color: Colors.white,
      height: 1,
      letterSpacing: 0.5,
    );

    final baseline = k.titleBaseline * s;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Transform.translate(
          offset: Offset(k.titleShiftLeftX * s, 0),
          child: Text('Сам ', style: leftStyle),
        ),
        Baseline(
          baseline: baseline + k.titleOShiftY * s,
          baselineType: TextBaseline.alphabetic,
          child: Transform.translate(
            offset: Offset(k.titleOShiftX * s, 0),
            child: _SafeAsset(
              path: 'assets/home/ic_title_o.png',
              width: k.titleOSize * s,
              height: k.titleOSize * s,
              color: Colors.white,
              fallbackIcon: Icons.radio_button_checked,
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(k.titleShiftRightX * s, 0),
          child: Text(' ДвижецЪ', style: rightStyle),
        ),
      ],
    );
  }
}

// ────────────────── левая панель ──────────────────
class _LeftMetalPanel extends StatelessWidget {
  const _LeftMetalPanel({
    required this.scale,
    required this.k,
    this.showBackground = true,
  });
  final double scale;
  final _K k;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = k.leftPanelRadius * s;

    Widget buildStack(int balance) {
      return Stack(
        children: [
          if (showBackground)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55202020),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: _PatternTile(
                        scale: k.panelPatternScale,
                        dx: k.panelPatternDx * s,
                        dy: k.panelPatternDy * s,
                      ),
                    ),
                    if (k.panelTintOpacity > 0)
                      Positioned.fill(
                        child: ColoredBox(
                          color: Colors.black.withOpacity(k.panelTintOpacity),
                        ),
                      ),
                  ],
                ),
              ),
            ),

          // ==== Меню ====
          Positioned(
            left: k.leftMenuPadL * s,
            right: k.leftMenuPadR * s,
            top: k.leftMenuPadT * s,
            bottom: k.leftMenuPadB * s,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth;
                return Stack(
                  children: [
                    // Мерч
                    Positioned(
                      left: k.menu1Dx * s,
                      top: k.menu1Top * s,
                      width: maxW * k.menu1WFactor.clamp(0.5, 1.0),
                      height: k.menu1Height * s,
                      child: _MenuItem(
                        iconPath: 'assets/home/ic_burger.png',
                        fallbackIcon: Icons.menu_rounded,
                        text: 'Мерч',
                        scale: s,
                        k: k,
                        widthPx: maxW * k.menu1WFactor.clamp(0.5, 1.0),
                        heightPx: k.menu1Height * s,
                        route: '/achievements',
                        textDx: k.menu1TextDx,
                        iconDx: k.menu1IconDx,
                        iconSize: k.menu1IconSize,
                        iconBoxSize: k.menu1IconBox,
                      ),
                    ),
                    // Турниры
                    Positioned(
                      left: k.menu2Dx * s,
                      top: k.menu2Top * s,
                      width: maxW * k.menu2WFactor.clamp(0.5, 1.0),
                      height: k.menu2Height * s,
                      child: _MenuItem(
                        iconPath: 'assets/home/ic_trophy.png',
                        fallbackIcon: Icons.emoji_events_rounded,
                        text: 'Турниры',
                        scale: s,
                        k: k,
                        widthPx: maxW * k.menu2WFactor.clamp(0.5, 1.0),
                        heightPx: k.menu2Height * s,
                        route: '/leaderboard',
                        textDx: k.menu2TextDx,
                        iconDx: k.menu2IconDx,
                        iconSize: k.menu2IconSize,
                        iconBoxSize: k.menu2IconBox,
                      ),
                    ),
                    // Новости
                    Positioned(
                      left: k.menu3Dx * s,
                      top: k.menu3Top * s,
                      width: maxW * k.menu3WFactor.clamp(0.5, 1.0),
                      height: k.menu3Height * s,
                      child: _MenuItem(
                        iconPath: 'assets/home/ic_news.png',
                        fallbackIcon: Icons.newspaper_rounded,
                        text: 'Новости',
                        scale: s,
                        k: k,
                        widthPx: maxW * k.menu3WFactor.clamp(0.5, 1.0),
                        heightPx: k.menu3Height * s,
                        route: '/news',
                        textDx: k.menu3TextDx,
                        iconDx: k.menu3IconDx,
                        iconSize: k.menu3IconSize,
                        iconBoxSize: k.menu3IconBox,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ==== Монета (бейдж) ====
          Positioned(
            left: k.coinDx * s,
            top: k.coinDy * s,
            child: GestureDetector(
              onTap:
                  () => CoinsTopUpDialog.show(
                    context,
                    scale: s,
                    balance: balance,
                  ),
              child: _SafeAsset(
                path: 'assets/home/badge_coin.png',
                width: 32 * s,
                height: 32 * s,
                fallback: const _FakeBadge(),
              ),
            ),
          ),

          // ==== Счётчик ====
          Positioned(
            left: k.coinScoreDx * s,
            top: k.coinScoreDy * s,
            child: GestureDetector(
              onTap:
                  () => CoinsTopUpDialog.show(
                    context,
                    scale: s,
                    balance: balance,
                  ),
              child: Container(
                width: k.scoreW * s,
                height: k.scoreH * s,
                padding: EdgeInsets.symmetric(horizontal: 10 * s),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E0E0E).withOpacity(0.7),
                  borderRadius: BorderRadius.circular(18 * s),
                  border: Border.all(
                    color: const Color(0xFF9CFF6A).withOpacity(0.85),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  '$balance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'RoadRage',
                    fontSize: k.scoreFont * s,
                    color: Colors.white,
                    height: 1,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return StreamBuilder<_BackendHomeData>(
      stream: _BackendHomeController.instance.stream,
      initialData: _BackendHomeController.instance.value,
      builder: (context, snapshot) {
        final balance = snapshot.data?.balance ?? 0;
        return buildStack(balance);
      },
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.iconPath,
    required this.text,
    required this.fallbackIcon,
    required this.scale,
    required this.k,
    required this.widthPx,
    required this.heightPx,
    this.route,
    this.textDx = 0,
    this.iconDx = 0,
    required this.iconSize,
    required this.iconBoxSize,
  });

  final String iconPath;
  final String text;
  final IconData fallbackIcon;
  final double scale;
  final _K k;

  final double widthPx;
  final double heightPx;

  final String? route;

  final double textDx;
  final double iconDx;

  final double iconSize;
  final double iconBoxSize;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    return GestureDetector(
      onTap: () {
        if (route != null) {
          Navigator.of(context).pushNamed(route!);
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: _SafeAsset(
              path: 'assets/home/btn_small.png',
              width: widthPx,
              height: heightPx,
              fit: BoxFit.fill,
              fallback: const _FakeBtnSmall(),
            ),
          ),

          // Иконка
          Positioned(
            left: (k.menuIconLeft + iconDx) * s,
            top: k.menuIconTop * s,
            width: iconBoxSize * s,
            height: iconBoxSize * s,
            child: Center(
              child: _SafeAsset(
                path: iconPath,
                width: iconSize * s,
                height: iconSize * s,
                fit: BoxFit.contain,
                fallbackIcon: fallbackIcon,
                color: Colors.white,
              ),
            ),
          ),

          // Текст
          Positioned(
            left: (k.menuTextLeft + textDx) * s,
            top: k.menuTextTop * s,
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'RoadRage',
                fontSize: k.menuFont * s,
                color: Colors.white,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────── центральная плашка (ник) ──────────────────
class _CenterPill extends StatelessWidget {
  const _CenterPill({this.scale = 1, this.width = 180, this.height = 40});
  final double scale;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = scale;

    Widget buildPill(String nickname) {
      return GestureDetector(
        onTap: () => Navigator.of(context).pushNamed('/profile'),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF92E2DE), Color(0xFF6EF953)],
            ),
            borderRadius: BorderRadius.circular(20 * s),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 18 * s),
          alignment: Alignment.center,
          child: Text(
            nickname,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'RoadRage',
              color: Colors.white,
              height: 1.0,
              fontSize: 14 * s,
            ),
          ),
        ),
      );
    }

    String fallbackNickname(String? nickname) {
      final v = nickname?.trim();
      if (v != null && v.isNotEmpty) return v;
      return 'Nikname';
    }

    return StreamBuilder<_BackendHomeData>(
      stream: _BackendHomeController.instance.stream,
      initialData: _BackendHomeController.instance.value,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final nickname = fallbackNickname(data?.nickname);
        return buildPill(nickname);
      },
    );
  }
}

// ─────────── фон-паттерн ───────────
class _PatternTile extends StatelessWidget {
  const _PatternTile({this.scale = 1.0, this.dx = 0.0, this.dy = 0.0});

  final double scale;
  final double dx;
  final double dy;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.scale(
        scale: scale,
        child: Image.asset(
          'assets/home/bg_pattern.png',
          repeat: ImageRepeat.repeat,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.fallback,
    this.fallbackIcon,
    this.altPath,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final Widget? fallback;
  final IconData? fallbackIcon;
  final String? altPath;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      color: color,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        if (altPath != null) {
          return Image.asset(
            altPath!,
            width: width,
            height: height,
            fit: fit,
            color: color,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) {
              if (fallback != null) return fallback!;
              if (fallbackIcon != null) {
                return Icon(
                  fallbackIcon,
                  color: color ?? Colors.white,
                  size: width ?? 24,
                );
              }
              return const SizedBox.shrink();
            },
          );
        }

        if (fallback != null) return fallback!;
        if (fallbackIcon != null) {
          return Icon(
            fallbackIcon,
            color: color ?? Colors.white,
            size: width ?? 24,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

// ====== фейки (на случай если ассеты не найдены в проекте) ======
class _FakeBtnSmall extends StatelessWidget {
  const _FakeBtnSmall();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
    );
  }
}

class _FakeBadge extends StatelessWidget {
  const _FakeBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF00FF66),
      ),
    );
  }
}

// ────────────────── константы макета ──────────────────
class _K {
  _K(this.s);

  final double s;

  // размеры макета
  final double designW = 275;
  final double designH = 580;

  // левая панель
  final double leftPanelTop = 90;
  final double leftPanelW = 113;
  final double leftPanelH = 420;
  final double leftPanelRadius = 24;

  // внутренние отступы меню
  final double leftMenuPadL = 6;
  final double leftMenuPadR = 6;
  final double leftMenuPadT = 58;
  final double leftMenuPadB = 10;

  // пункты меню
  final double menu1Top = 0;
  final double menu1Height = 58;
  final double menu1WFactor = 1.00;
  final double menu1Dx = 0;

  final double menu2Top = 72;
  final double menu2Height = 58;
  final double menu2WFactor = 1.00;
  final double menu2Dx = 0;

  final double menu3Top = 144;
  final double menu3Height = 58;
  final double menu3WFactor = 1.00;
  final double menu3Dx = 0;

  // общие параметры кнопки-меню
  final double menuFont = 22;
  final double menuIconLeft = 12;
  final double menuIconTop = 12;
  final double menuTextLeft = 52;
  final double menuTextTop = 20;

  // индивидуальные сдвиги текста/иконок
  final double menu1TextDx = 0;
  final double menu1IconDx = 0;
  final double menu1IconSize = 22;
  final double menu1IconBox = 30;

  final double menu2TextDx = 0;
  final double menu2IconDx = 0;
  final double menu2IconSize = 24;
  final double menu2IconBox = 30;

  final double menu3TextDx = 0;
  final double menu3IconDx = 0;
  final double menu3IconSize = 24;
  final double menu3IconBox = 30;

  // coin badge + score
  final double coinDx = 6;
  final double coinDy = 14;

  final double coinScoreDx = 44;
  final double coinScoreDy = 16;

  final double scoreW = 62;
  final double scoreH = 28;
  final double scoreFont = 18;

  // центральная плашка
  final double centerPillTop = 22;
  final double centerPillW = 172;
  final double centerPillH = 40;

  // play button
  final double playBtnTop = 90;
  final double playBtnW = 155;
  final double playBtnH = 420;
  final double playBtnRadius = 24;

  // title
  final double titleFontSize = 36;
  final double titleBaseline = 24;
  final double titleShiftLeftX = -2;
  final double titleShiftRightX = -4;
  final double titleOShiftX = 0;
  final double titleOShiftY = 2;
  final double titleOSize = 30;

  // паттерны
  final double panelPatternScale = 1.0;
  final double panelPatternDx = -20;
  final double panelPatternDy = -10;
  final double panelTintOpacity = 0.10;

  final double playPatternScale = 1.0;
  final double playPatternDx = -20;
  final double playPatternDy = -10;
  final double playTintOpacity = 0.10;
}
