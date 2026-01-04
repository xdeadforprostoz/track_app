// lib/ui/screens/rc_drive_screen.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:track_app/rc/tcp_client.dart';

import '../../../rc/control_schemes.dart';
import '../../widgets/rc_controls.dart';

// ==== Нативный жёсткий лок ориентации (канал) ====
const MethodChannel _orientationCh = MethodChannel('app/orientation');

Future<void> _forceNativeLandscape() async {
  try {
    await _orientationCh.invokeMethod('lockLandscape');
  } catch (_) {
    // если нативный канал не подключен — игнор
  }
}

Future<void> _unlockNativeOrientation() async {
  try {
    await _orientationCh.invokeMethod('unlock');
  } catch (_) {}
}

// Единая функция «вдавить» горизонталь на уровне Flutter + нативки
Future<void> _enforceLandscape() async {
  // Flutter
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Native
  unawaited(_forceNativeLandscape());
}

class DriveUiConfig {
  final double shadowBlur;
  final double shadowOpacity;

  // Джойстики
  final Alignment joyLeftAlign;
  final double joyLeftSize;
  final Alignment joyRightAlign;
  final double joyRightSize;
  final double knobFactor;

  // Педали (визуальные размеры/позиции)
  final Alignment brakeAlign;
  final Size brakeSize;
  final Alignment gasAlign;
  final Size gasSize;

  // Педали — СКЕЙЛЫ ХИТ-ЗОНЫ (умножаются на визуальный размер контейнера хит-зоны)
  final double brakeHitScaleX;
  final double brakeHitScaleY;
  final double gasHitScaleX;
  final double gasHitScaleY;

  // Педали — ТОЛЬКО ВИЗУАЛЬНЫЙ SCALE (НЕ меняет зону тапа)
  final double brakeVisualScale;
  final double gasVisualScale;

  // Стрелки
  final Alignment leftArrowAlign;
  final Alignment rightArrowAlign;
  final double arrowSize;

  const DriveUiConfig({
    this.shadowBlur = 10,
    this.shadowOpacity = 0.18,

    this.joyLeftAlign = const Alignment(-0.82, 0.80),
    this.joyLeftSize = 160,
    this.joyRightAlign = const Alignment(0.82, 0.80),
    this.joyRightSize = 160,
    this.knobFactor = 0.80,

    this.brakeAlign = const Alignment(-0.90, 0.25),
    this.brakeSize = const Size(56, 160),
    this.gasAlign = const Alignment(-0.78, 0.82),
    this.gasSize = const Size(170, 102),

    // держи умеренно (0.4–0.9), чтобы зоны не перекрывались
    this.brakeHitScaleX = 0.5,
    this.brakeHitScaleY = 0.5,
    this.gasHitScaleX = 0.5,
    this.gasHitScaleY = 0.5,

    this.brakeVisualScale = 2.0,
    this.gasVisualScale = 2.0,

    this.leftArrowAlign = const Alignment(0.72, 0.82),
    this.rightArrowAlign = const Alignment(0.90, 0.82),
    this.arrowSize = 76,
  });

  factory DriveUiConfig.forScheme(RcControlScheme s) {
    switch (s) {
      case RcControlScheme.twoJoysticks:
        return const DriveUiConfig(
          joyLeftAlign: Alignment(-0.82, 0.80),
          joyRightAlign: Alignment(0.82, 0.80),
          joyLeftSize: 160,
          joyRightSize: 160,
          knobFactor: 0.35,
        );
      case RcControlScheme.pedalsArrows:
        return const DriveUiConfig(
          brakeAlign: Alignment(-0.90, 0.25), brakeSize: Size(56, 160),
          gasAlign:   Alignment(-0.78, 0.82), gasSize:   Size(170, 102),
          leftArrowAlign: Alignment(0.72, 0.82),
          rightArrowAlign: Alignment(0.90, 0.82),
          arrowSize: 76,
          shadowBlur: 8, shadowOpacity: 0.12,
        );
      case RcControlScheme.pedalsJoystick:
        return const DriveUiConfig(
          brakeAlign: Alignment(-0.90, 0.25), brakeSize: Size(56, 160),
          gasAlign:   Alignment(-0.78, 0.82), gasSize:   Size(170, 102),
          joyRightAlign: Alignment(0.85, 0.82),
          joyRightSize: 160,
          knobFactor: 0.35,
          shadowBlur: 8, shadowOpacity: 0.12,
        );
    }
  }
}

/// ---------------- MJPEG widget ----------------

class MjpegView extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final int maxFps;
  final int maxBufferMb;

  const MjpegView({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.maxFps = 20,
    this.maxBufferMb = 8,
  });

  @override
  State<MjpegView> createState() => _MjpegViewState();
}

class _MjpegViewState extends State<MjpegView> {
  final HttpClient _client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  final List<int> _soi = const [0xFF, 0xD8];
  final List<int> _eoi = const [0xFF, 0xD9];

  bool _running = true;
  Uint8List? _frame;
  Uint8List _buf = Uint8List(0);

  int get _maxBufBytes => widget.maxBufferMb * 1024 * 1024;
  late final int _minUiFrameIntervalMs;
  int _lastUiMs = 0;

  @override
  void initState() {
    super.initState();
    _minUiFrameIntervalMs = (1000 / math.max(1, widget.maxFps)).floor();
    _start();
  }

  @override
  void dispose() {
    _running = false;
    _client.close(force: true);
    super.dispose();
  }

  Future<void> _start() async {
    while (_running && mounted) {
      try {
        final uri = Uri.parse(widget.url);
        final req = await _client.getUrl(uri);
        req.headers.set(HttpHeaders.userAgentHeader, 'Flutter-MJPEG');
        req.headers.set(HttpHeaders.acceptHeader, 'multipart/x-mixed-replace,image/jpeg,*/*');

        final res = await req.close();
        if (res.statusCode != 200) {
          // Без текстовых статусов — просто ждём и пробуем снова.
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }

        await for (final List<int> chunk in res) {
          if (!_running || !mounted) break;
          _append(chunk);
          _parseFrames();
          _trimIfHuge();
        }
      } catch (_) {
        if (!_running) break;
        await Future.delayed(const Duration(milliseconds: 600));
      }
    }
  }

  void _append(List<int> chunk) {
    final Uint8List c = (chunk is Uint8List) ? chunk : Uint8List.fromList(chunk);
    if (_buf.isEmpty) {
      _buf = c;
      return;
    }
    final res = Uint8List(_buf.length + c.length);
    res.setRange(0, _buf.length, _buf);
    res.setRange(_buf.length, res.length, c);
    _buf = res;
  }

  void _trimIfHuge() {
    if (_buf.length <= _maxBufBytes) return;
    const keep = 1024 * 1024;
    _buf = _buf.sublist(_buf.length - keep);
  }

  int _indexOf(Uint8List data, List<int> pat, [int start = 0]) {
    if (pat.isEmpty || data.isEmpty || start >= data.length) return -1;
    final first = pat.first;
    for (int i = start; i <= data.length - pat.length; i++) {
      if (data[i] == first) {
        bool ok = true;
        for (int j = 1; j < pat.length; j++) {
          if (data[i + j] != pat[j]) { ok = false; break; }
        }
        if (ok) return i;
      }
    }
    return -1;
  }

  bool _parseFrames() {
    int start = _indexOf(_buf, _soi, 0);
    if (start == -1) {
      if (_buf.length > 512 * 1024) {
        _buf = _buf.sublist(_buf.length - 512 * 1024);
      }
      return false;
    }

    int searchFrom = start + 2;
    int end = _indexOf(_buf, _eoi, searchFrom);
    if (end == -1) return false;

    int lastFrameStart = start;
    int lastFrameEnd = end + 2;
    while (true) {
      final nextStart = _indexOf(_buf, _soi, lastFrameEnd);
      if (nextStart == -1) break;
      final nextEnd = _indexOf(_buf, _eoi, nextStart + 2);
      if (nextEnd == -1) break;
      lastFrameStart = nextStart;
      lastFrameEnd = nextEnd + 2;
    }

    final frame = _buf.sublist(lastFrameStart, lastFrameEnd);
    _buf = _buf.sublist(lastFrameEnd);

    final now = DateTime.now().millisecondsSinceEpoch;
    if (_frame == null || (now - _lastUiMs) >= _minUiFrameIntervalMs) {
      _lastUiMs = now;
      if (mounted) setState(() => _frame = frame); else _frame = frame;
      return true;
    } else {
      _frame = frame;
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = (_frame == null)
        ? const ColoredBox(color: Colors.black)
        : Image.memory(
            _frame!,
            gaplessPlayback: true,
            fit: widget.fit,
            filterQuality: FilterQuality.low,
          );

    return Stack(
      children: [
        Positioned.fill(child: child),
        // До первого кадра — только затемнение и крутилка (без текстов).
        if (_frame == null)
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              color: Colors.black54,
              child: const SizedBox(
                width: 40, height: 40,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ),
          ),
      ],
    );
  }
}

/// ---------------- Экран управления ----------------

class RcDriveScreen extends StatefulWidget {
  final RcControlScheme scheme;

  /// MJPEG URL (пример: 'http://192.168.4.1:9081')
  final String url;

  /// UDP хост (без схемы): '192.168.4.1'
  final String host;

  /// UDP порт управления (пример: 52105)
  final int port;

  /// Если true — команды шлём ТОЛЬКО когда есть TCP-линк.
  final bool requireTcpLink;

  /// Порт TCP-сервера на малине (если нужен линк). Если null — TCP не используем.
  final int? tcpPort;

  final DriveUiConfig ui;

  RcDriveScreen({
    super.key,
    required this.scheme,
    this.url = 'http://192.168.0.158',
    this.host = '192.168.0.158',
    this.port = 52105,
    this.requireTcpLink = true,
    this.tcpPort = 50501,
    DriveUiConfig? ui,
  }) : ui = ui ?? DriveUiConfig.forScheme(scheme);

  @override
  State<RcDriveScreen> createState() => _RcDriveScreenState();
}

class _RcDriveScreenState extends State<RcDriveScreen>
    with WidgetsBindingObserver {

  // TCP
  TcpClient? _tcp;
  bool _tcpConnected = false;

  // UDP
  RawDatagramSocket? _udp;
  InternetAddress? _dest;
  int? _destPort;

  int _left = 0, _right = 0, _up = 0, _down = 0;
  Uint8List _lastSent = Uint8List.fromList([0, 0, 0, 0]);

  // Периодическая повторная отправка текущего состояния
  static const int _activeRepeatMs = 90;      // пока удерживаешь — спамим раз в 90мс
  Timer? _activeRepeatTimer;

  // Keepalive в простое (когда ВСЕ нули)
  static const int _keepAliveMs = 1000;
  Timer? _keepAliveTimer;

  // Мягкий фейлсейф (если вдруг потеряли pointerUp)
  static const int _failsafeIdleMs = 2200;
  Timer? _failsafeTimer;
  DateTime _lastActivityTs = DateTime.now();

  // Жёсткое «дожимание» ландшафта в первые секунды
  Timer? _enforceBurstTimer;
  int _enforceTicks = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    // Моментально фиксируем ориентацию (без условий)
    unawaited(_enforceLandscape());

    // Немного «дожмём» первые ~3 секунды
    _enforceBurstTimer = Timer.periodic(const Duration(milliseconds: 250), (t) async {
      _enforceTicks++;
      await _enforceLandscape();
      if (_enforceTicks >= 12) {
        t.cancel();
        _enforceBurstTimer = null;
      }
    });

    _initUdp();
    if (widget.tcpPort != null) {
      _initTcp(port: widget.tcpPort!);
    }

    // keepalive для простоя (когда состояние не меняется)
    _keepAliveTimer = Timer.periodic(const Duration(milliseconds: _keepAliveMs), (_) {
      _sendIfChanged(force: true); // нули тоже шлём
    });

    // фейлсейф: если долго не было активности — отправим STOP
    _failsafeTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      final idle = DateTime.now().difference(_lastActivityTs).inMilliseconds;
      final anyActive = (_left | _right | _up | _down) != 0;
      if (anyActive && idle >= _failsafeIdleMs) {
        _left = _right = _up = _down = 0;
        _sendIfChanged(force: true, bypassTcpGuard: true);
        _updateActiveRepeatTimer(); // остановим повтор
      }
    });
  }

  // Любые изменения метрик — снова вдавливаем ландшафт
  @override
  void didChangeMetrics() {
    unawaited(_enforceLandscape());
  }

  // Вернулись из бэкграунда — снова вдавливаем
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_enforceLandscape());
    }
  }

  @override
  void dispose() {
    _left = _right = _up = _down = 0;
    _sendIfChanged(force: true, bypassTcpGuard: true); // гарантированный STOP

    _activeRepeatTimer?.cancel();
    _keepAliveTimer?.cancel();
    _failsafeTimer?.cancel();
    _enforceBurstTimer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    _tcp?.stop();
    _udp?.close();

    unawaited(_unlockNativeOrientation());
    super.dispose();
  }

  Future<void> _initTcp({required int port}) async {
    String tcpHost = widget.host.trim();
    final uri = Uri.tryParse(tcpHost);
    if (uri != null && uri.host.isNotEmpty) tcpHost = uri.host;

    try {
      final client = TcpClient(tcpHost, port);
      _tcp = client;

      unawaited(client.start(
        onConnected: () {
          if (!mounted) return;
          setState(() => _tcpConnected = true);
          _sendIfChanged(force: true);
        },
        onDisconnected: () {
          if (!mounted) return;
          setState(() => _tcpConnected = false);
          // при потере TCP — мгновенный STOP в UDP
          _left = _right = _up = _down = 0;
          _sendIfChanged(force: true, bypassTcpGuard: true);
          _updateActiveRepeatTimer();
        },
      ));
    } catch (_) {
      if (mounted) setState(() => _tcpConnected = false);
    }
  }

  Future<void> _initUdp() async {
    try {
      _udp ??= await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _udp!.broadcastEnabled = true;

      String host = widget.host.trim();
      final maybeUri = Uri.tryParse(host);
      if (maybeUri != null && maybeUri.host.isNotEmpty) host = maybeUri.host;

      final parsed = InternetAddress.tryParse(host);
      if (parsed != null) {
        _dest = parsed;
      } else {
        final list = await InternetAddress.lookup(host);
        if (list.isNotEmpty) _dest = list.first;
      }
      _destPort = widget.port;
    } catch (_) {}
  }

  void _touch() => _lastActivityTs = DateTime.now();

  void _updateActiveRepeatTimer() {
    final anyActive = (_left | _right | _up | _down) != 0;
    if (anyActive) {
      _activeRepeatTimer ??= Timer.periodic(
        const Duration(milliseconds: _activeRepeatMs),
        (_) {
          _touch(); // считаем, что удержание продолжается
          _sendIfChanged(force: true);
        },
      );
    } else {
      _activeRepeatTimer?.cancel();
      _activeRepeatTimer = null;
    }
  }

  void _sendRaw(Uint8List bytes, {bool bypassTcpGuard = false}) {
    if (!bypassTcpGuard && widget.requireTcpLink && !_tcpConnected) return;
    if (_udp == null || _dest == null || _destPort == null) return;
    try { _udp!.send(bytes, _dest!, _destPort!); } catch (_) {}
  }

  void _sendIfChanged({bool force = false, bool bypassTcpGuard = false}) {
    final bytes = Uint8List.fromList([_left, _right, _up, _down]);
    if (!force && _arraysEq(bytes, _lastSent)) return;
    _sendRaw(bytes, bypassTcpGuard: bypassTcpGuard);
    _lastSent = bytes;
  }

  bool _arraysEq(Uint8List a, Uint8List b) {
    if (a.lengthInBytes != b.lengthInBytes) return false;
    for (int i = 0; i < a.lengthInBytes; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _setLeft(bool pressed)  { final v = pressed ? 1 : 0; if (_left  != v) { _left  = v; _touch(); _sendIfChanged(); _updateActiveRepeatTimer(); } }
  void _setRight(bool pressed) { final v = pressed ? 1 : 0; if (_right != v) { _right = v; _touch(); _sendIfChanged(); _updateActiveRepeatTimer(); } }
  void _setUp(bool pressed)    { final v = pressed ? 1 : 0; if (_up    != v) { _up    = v; _touch(); _sendIfChanged(); _updateActiveRepeatTimer(); } }
  void _setDown(bool pressed)  { final v = pressed ? 1 : 0; if (_down  != v) { _down  = v; _touch(); _sendIfChanged(); _updateActiveRepeatTimer(); } }

  @override
  Widget build(BuildContext context) {
    // На всякий: после каждого кадра снова прижимаем ландшафт
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_enforceLandscape());
    });

    final ui = widget.ui;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: MjpegView(
              url: widget.url,
              fit: BoxFit.contain,
              maxFps: 20,
              maxBufferMb: 8,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: false,
              child: Stack(children: _buildOverlay(ui)),
            ),
          ),
          Positioned(
            left: 12, top: 10,
            child: Row(
              children: [
                Icon(
                  (widget.tcpPort != null)
                      ? (_tcpConnected ? Icons.link : Icons.link_off)
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: (widget.tcpPort != null)
                      ? (_tcpConnected ? Colors.greenAccent : Colors.redAccent)
                      : Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  (widget.tcpPort != null)
                      ? (_tcpConnected ? 'TCP CONNECTED' : 'TCP NO LINK')
                      : 'TCP OFF',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOverlay(DriveUiConfig ui) {
    switch (widget.scheme) {
      case RcControlScheme.twoJoysticks:
        return [
          Align(
            alignment: ui.joyLeftAlign,
            child: JoystickGreen(
              axis: JoystickAxis.vertical,
              size: ui.joyLeftSize,
              knobFactor: ui.knobFactor,
              onChanged: (dx, dy) { _setUp(dy < -0.25); _setDown(dy > 0.25); },
            ),
          ),
          Align(
            alignment: ui.joyRightAlign,
            child: JoystickGreen(
              axis: JoystickAxis.horizontal,
              size: ui.joyRightSize,
              knobFactor: ui.knobFactor,
              onChanged: (dx, dy) { _setLeft(dx < -0.25); _setRight(dx > 0.25); },
            ),
          ),
        ];

      case RcControlScheme.pedalsArrows:
        return [
          // ==== ТОРМОЗ ====
          Align(
            alignment: ui.brakeAlign,
            child: SizedBox(
              // ТОЛЬКО ХИТ-ЗОНА
              width:  ui.brakeSize.width  * ui.brakeHitScaleX,
              height: ui.brakeSize.height * ui.brakeHitScaleY,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Визуал педали — масштабируем отдельно
                  IgnorePointer(
                    child: OverflowBox(
                      minWidth: 0, minHeight: 0,
                      maxWidth: double.infinity, maxHeight: double.infinity,
                      child: Transform.scale(
                        scale: ui.brakeVisualScale,
                        child: SizedBox(
                          width: ui.brakeSize.width,
                          height: ui.brakeSize.height,
                          child: PedalMetal(
                            reverse: true,
                            size: ui.brakeSize,
                            onValue: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                  _PedalHitBox(
                    reverse: true,
                    onValue: (v) => _setDown(v > 0.15),
                  ),
                ],
              ),
            ),
          ),
          // ==== ГАЗ ====
          Align(
            alignment: ui.gasAlign,
            child: SizedBox(
              width:  ui.gasSize.width  * ui.gasHitScaleX,
              height: ui.gasSize.height * ui.gasHitScaleY,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  IgnorePointer(
                    child: OverflowBox(
                      minWidth: 0, minHeight: 0,
                      maxWidth: double.infinity, maxHeight: double.infinity,
                      child: Transform.scale(
                        scale: ui.gasVisualScale,
                        child: SizedBox(
                          width: ui.gasSize.width,
                          height: ui.gasSize.height,
                          child: PedalMetal(
                            size: ui.gasSize,
                            onValue: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                  _PedalHitBox(
                    reverse: false,
                    onValue: (v) => _setUp(v > 0.15),
                  ),
                ],
              ),
            ),
          ),
          // ==== Стрелки руля ====
          Align(
            alignment: ui.leftArrowAlign,
            child: ArrowsGreen(
              buttonSize: ui.arrowSize,
              shadowBlur: ui.shadowBlur,
              shadowOpacity: ui.shadowOpacity,
              onLeft:  (p) => _setLeft(p),
              onRight: (p) => _setRight(p),
            ),
          ),
        ];

      case RcControlScheme.pedalsJoystick:
        return [
          // ==== ТОРМОЗ ====
          Align(
            alignment: ui.brakeAlign,
            child: SizedBox(
              width:  ui.brakeSize.width  * ui.brakeHitScaleX,
              height: ui.brakeSize.height * ui.brakeHitScaleY,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  IgnorePointer(
                    child: OverflowBox(
                      minWidth: 0, minHeight: 0,
                      maxWidth: double.infinity, maxHeight: double.infinity,
                      child: Transform.scale(
                        scale: ui.brakeVisualScale,
                        child: SizedBox(
                          width: ui.brakeSize.width,
                          height: ui.brakeSize.height,
                          child: PedalMetal(
                            reverse: true,
                            size: ui.brakeSize,
                            onValue: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                  _PedalHitBox(
                    reverse: true,
                    onValue: (v) => _setDown(v > 0.15),
                  ),
                ],
              ),
            ),
          ),
          // ==== ГАЗ ====
          Align(
            alignment: ui.gasAlign,
            child: SizedBox(
              width:  ui.gasSize.width  * ui.gasHitScaleX,
              height: ui.gasSize.height * ui.gasHitScaleY,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  IgnorePointer(
                    child: OverflowBox(
                      minWidth: 0, minHeight: 0,
                      maxWidth: double.infinity, maxHeight: double.infinity,
                      child: Transform.scale(
                        scale: ui.gasVisualScale,
                        child: SizedBox(
                          width: ui.gasSize.width,
                          height: ui.gasSize.height,
                          child: PedalMetal(
                            size: ui.gasSize,
                            onValue: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                  _PedalHitBox(
                    reverse: false,
                    onValue: (v) => _setUp(v > 0.15),
                  ),
                ],
              ),
            ),
          ),
          // ==== Джойстик поворота ====
          Align(
            alignment: ui.joyRightAlign,
            child: JoystickGreen(
              axis: JoystickAxis.horizontal,
              size: ui.joyRightSize,
              knobFactor: ui.knobFactor,
              onChanged: (dx, dy) { _setLeft(dx < -0.25); _setRight(dx > 0.25); },
            ),
          ),
        ];
    }
  }
}

/// Прозрачная хит-зона педали.
class _PedalHitBox extends StatefulWidget {
  final bool reverse; // true: «сверху вниз» (тормоз), false: «снизу вверх» (газ)
  final ValueChanged<double> onValue;

  const _PedalHitBox({
    required this.reverse,
    required this.onValue,
  });

  @override
  State<_PedalHitBox> createState() => _PedalHitBoxState();
}

class _PedalHitBoxState extends State<_PedalHitBox> {
  double _value = 0;

  void _emit(double v) {
    v = v.clamp(0.0, 1.0);
    if ((v - _value).abs() >= 0.01) {
      _value = v;
      widget.onValue(v);
    }
  }

  void _handle(Offset localPos, Size size) {
    final h = size.height <= 0 ? 1.0 : size.height.toDouble();
    double raw = 1.0 - (localPos.dy / h); // 0..1 снизу->вверх
    if (widget.reverse) {
      raw = (localPos.dy / h); // 0..1 сверху->вниз
    }
    _emit(raw);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final size = Size(c.maxWidth, c.maxHeight);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (d) => _handle(d.localPosition, size),
        onPanUpdate: (d) => _handle(d.localPosition, size),
        onPanEnd: (_) => _emit(0),
        onTapDown: (d) => _handle(d.localPosition, size),
        onTapUp: (_) => _emit(0),
        onTapCancel: () => _emit(0),
        child: const SizedBox.expand(),
      );
    });
  }
}