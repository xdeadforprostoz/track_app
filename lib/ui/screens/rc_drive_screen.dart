// lib/ui/screens/rc_drive_screen.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:track_app/rc/tcp_client.dart'; // <-- было trp_client.dart

import '../../rc/control_schemes.dart';
import '../widgets/rc_controls.dart';

/// Конфиг расположения и размеров оверлея управления
class DriveUiConfig {
  final double shadowBlur;
  final double shadowOpacity;
  final Alignment joyLeftAlign;
  final double joyLeftSize;
  final Alignment joyRightAlign;
  final double joyRightSize;
  final double knobFactor;
  final Alignment brakeAlign;
  final Size brakeSize;
  final Alignment gasAlign;
  final Size gasSize;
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
    this.knobFactor = 0.60,
    this.brakeAlign = const Alignment(-0.90, 0.25),
    this.brakeSize = const Size(56, 160),
    this.gasAlign = const Alignment(-0.78, 0.82),
    this.gasSize = const Size(170, 102),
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
          knobFactor: 0.60,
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
          knobFactor: 0.60,
          shadowBlur: 8, shadowOpacity: 0.12,
        );
    }
  }
}

/// ---------------- MJPEG widget (без WebView) ----------------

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
  final List<int> _soi = const [0xFF, 0xD8]; // JPEG start
  final List<int> _eoi = const [0xFF, 0xD9]; // JPEG end

  bool _running = true;
  Uint8List? _frame;
  Uint8List _buf = Uint8List(0);

  int get _maxBufBytes => widget.maxBufferMb * 1024 * 1024;
  late final int _minUiFrameIntervalMs;
  int _lastUiMs = 0;

  String? _status; // показываем пользователю, что происходит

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

  void _setStatus(String? s) {
    if (!mounted) return;
    setState(() => _status = s);
    debugPrint('[MJPEG] $s');
  }

  Future<void> _start() async {
    while (_running && mounted) {
      try {
        _setStatus('connecting: ${widget.url}');
        final uri = Uri.parse(widget.url);
        final req = await _client.getUrl(uri);
        req.headers.set(HttpHeaders.userAgentHeader, 'Flutter-MJPEG');
        req.headers.set(HttpHeaders.acceptHeader, 'multipart/x-mixed-replace,image/jpeg,*/*');

        final res = await req.close();
        _setStatus('http ${res.statusCode}');
        if (res.statusCode != 200) {
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }

        await for (final List<int> chunk in res) {
          if (!_running || !mounted) break;
          _append(chunk);
          if (_parseFrames()) {
            // как только получили первый кадр — прячем статус
            if (_status != null) _setStatus(null);
          }
          _trimIfHuge();
        }
      } catch (e) {
        if (!_running) break;
        _setStatus('error: $e');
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

  /// Возвращает true, если сформирован новый кадр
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

    // Статус/ошибки поверх (чтобы видеть, что происходит)
    return Stack(
      children: [
        Positioned.fill(child: child),
        if (_status != null) Positioned.fill(
          child: Container(
            alignment: Alignment.center,
            color: Colors.black54,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40, height: 40,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _status!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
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
  /// MJPEG URL, например: 'http://192.168.4.1:9081'
  final String url;
  /// UDP хост, например: '192.168.4.1' (без http://)
  final String host;
  /// UDP порт, например: 52105
  final int port;
  final DriveUiConfig ui;

  RcDriveScreen({
    super.key,
    required this.scheme,
    required this.url,
    required this.host,
    required this.port,
    DriveUiConfig? ui,
  }) : ui = ui ?? DriveUiConfig.forScheme(scheme);

  @override
  State<RcDriveScreen> createState() => _RcDriveScreenState();
}

class _RcDriveScreenState extends State<RcDriveScreen> {
  // ---------------- TCP (KEEP_ALIVE) ----------------
  TcpClient? _tcp;
  bool _tcpConnected = false;

  // ---------------- UDP ----------------
  RawDatagramSocket? _udp;
  InternetAddress? _dest;
  int? _destPort;

  int _left = 0, _right = 0, _up = 0, _down = 0;
  Uint8List _lastSent = Uint8List.fromList([0, 0, 0, 0]);

  // Включим небольшой UDP keepalive, чтобы состояние периодически уходило
  static const int _keepAliveMs = 1500;
  Timer? _keepAliveTimer;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initUdp();
    _initTcp();

    if (_keepAliveMs > 0) {
      _keepAliveTimer = Timer.periodic(
        const Duration(milliseconds: _keepAliveMs),
        (_) => _sendIfChanged(force: true),
      );
    }
  }

  @override
  void dispose() {
    _left = _right = _up = _down = 0;
    _sendIfChanged(force: true);

    _keepAliveTimer?.cancel();
    _tcp?.stop();
    _udp?.close();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  Future<void> _initTcp() async {
    // Разбираем host (на случай, если прилетело "http://IP:port")
    String tcpHost = widget.host.trim();
    final uri = Uri.tryParse(tcpHost);
    if (uri != null && uri.host.isNotEmpty) tcpHost = uri.host;

    _tcp = TcpClient(tcpHost, 50501, keepAliveInterval: const Duration(seconds: 2));
    unawaited(_tcp!.start(
      onConnected: () {
        if (!mounted) return;
        setState(() => _tcpConnected = true);
        // как только подключились — продублируем текущее состояние
        _sendIfChanged(force: true);
      },
      onDisconnected: () {
        if (!mounted) return;
        setState(() => _tcpConnected = false);
      },
    ));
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
    } catch (e) {
      debugPrint('[UDP] init error: $e');
    }
  }

  void _sendIfChanged({bool force = false}) {
    if (!_tcpConnected) return;                      // <-- без TCP не шлём
    if (_udp == null || _dest == null || _destPort == null) return;

    final bytes = Uint8List.fromList([_left, _right, _up, _down]);
    if (!force && _arraysEq(bytes, _lastSent)) return;

    try {
      _udp!.send(bytes, _dest!, _destPort!);
      _lastSent = bytes;
    } catch (e) {
      debugPrint('[UDP] send error: $e');
    }
  }

  bool _arraysEq(Uint8List a, Uint8List b) {
    if (a.lengthInBytes != b.lengthInBytes) return false;
    for (int i = 0; i < a.lengthInBytes; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _setLeft(bool pressed) { final v = pressed ? 1 : 0; if (_left != v) { _left = v; _sendIfChanged(); } }
  void _setRight(bool pressed){ final v = pressed ? 1 : 0; if (_right!= v) { _right= v; _sendIfChanged(); } }
  void _setUp(bool pressed)   { final v = pressed ? 1 : 0; if (_up   != v) { _up   = v; _sendIfChanged(); } }
  void _setDown(bool pressed) { final v = pressed ? 1 : 0; if (_down != v) { _down = v; _sendIfChanged(); } }

  @override
  Widget build(BuildContext context) {
    final ui = widget.ui;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Видео — чистый Flutter (без WebView)
          Positioned.fill(
            child: MjpegView(
              url: widget.url,
              fit: BoxFit.contain,
              maxFps: 20,
              maxBufferMb: 8,
            ),
          ),
          // Оверлей управления
          Positioned.fill(
            child: IgnorePointer(
              ignoring: false,
              child: Stack(children: _buildOverlay(ui)),
            ),
          ),
          // Индикатор статуса TCP (необязательно)
          Positioned(
            left: 12, top: 10,
            child: Row(
              children: [
                Icon(_tcpConnected ? Icons.link : Icons.link_off,
                    size: 18,
                    color: _tcpConnected ? Colors.greenAccent : Colors.redAccent),
                const SizedBox(width: 6),
                Text(_tcpConnected ? 'CONNECTED' : 'NO LINK',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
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
          Align(
            alignment: ui.brakeAlign,
            child: PedalMetal(reverse: true, size: ui.brakeSize, onValue: (v) => _setDown(v > 0.15)),
          ),
          Align(
            alignment: ui.gasAlign,
            child: PedalMetal(size: ui.gasSize, onValue: (v) => _setUp(v > 0.15)),
          ),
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
          Align(
            alignment: ui.brakeAlign,
            child: PedalMetal(reverse: true, size: ui.brakeSize, onValue: (v) => _setDown(v > 0.15)),
          ),
          Align(
            alignment: ui.gasAlign,
            child: PedalMetal(size: ui.gasSize, onValue: (v) => _setUp(v > 0.15)),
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
    }
  }
}
