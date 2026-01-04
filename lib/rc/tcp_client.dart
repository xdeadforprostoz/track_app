// lib/rc/tcp_client.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class TcpClient {
  final String host;
  final int port;

  final Duration reconnectDelay;
  final Duration connectTimeout;

  Socket? _sock;
  StreamSubscription<String>? _lineSub;
  bool _running = false;

  VoidCallback? _onConnected;
  VoidCallback? _onDisconnected;

  Timer? _hbTimer; // user-level keepalive

  TcpClient(
    this.host,
    this.port, {
    this.reconnectDelay = const Duration(seconds: 2),
    this.connectTimeout = const Duration(seconds: 10),
  });

  Future<void> start({
    VoidCallback? onConnected,
    VoidCallback? onDisconnected,
  }) async {
    _onConnected = onConnected;
    _onDisconnected = onDisconnected;
    _running = true;
    unawaited(_loop());
  }

  Future<void> _loop() async {
    while (_running) {
      try {
        debugPrint('[TCP] connecting to $host:$port ...');
        final sock = await Socket.connect(host, port, timeout: connectTimeout);
        sock.setOption(SocketOption.tcpNoDelay, true);
        _sock = sock;
        debugPrint('[TCP] connected');
        _onConnected?.call();

        // --- читаем ПОСТРОЧНО ---
        // ВАЖНО: используем decoder.bind(sock), чтобы не было ошибки типов
        final stringStream = utf8.decoder.bind(sock); // Stream<String>
        _lineSub = stringStream
            .transform(const LineSplitter())           // -> Stream<String> (по строкам)
            .listen(
          _onLine,
          onDone: _onSockDone,
          onError: (e, st) {
            debugPrint('[TCP] error: $e');
            _onSockDone();
          },
          cancelOnError: true,
        );

        // user-level keepalive раз в 1с
        _hbTimer?.cancel();
        _hbTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          _sendAsciiLine('KEEP_ALIVE');
        });

        // ждём закрытия
        final done = Completer<void>();
        sock.done.then((_) {
          if (!done.isCompleted) done.complete();
        }).catchError((_) {
          if (!done.isCompleted) done.complete();
        });
        await done.future;
      } catch (e) {
        debugPrint('[TCP] connect error: $e');
      } finally {
        await _lineSub?.cancel();
        _lineSub = null;
        _hbTimer?.cancel();
        _hbTimer = null;
        try {
          await _sock?.close();
        } catch (_) {}
        _sock = null;
        _onDisconnected?.call();
        if (_running) {
          debugPrint('[TCP] reconnect in ${reconnectDelay.inMilliseconds} ms');
          await Future.delayed(reconnectDelay);
        }
      }
    }
  }

  void _onLine(String line) {
    final s = line.trim();
    if (s.isEmpty) return;

    debugPrint('[TCP] <= "$s"');

    // Сервер шлёт KEEP_ALIVE -> эхо-ответ
    if (s.contains('KEEP_ALIVE')) {
      _sendAsciiLine('KEEP_ALIVE');
    }
    // здесь можно разбирать другие команды
  }

  void _onSockDone() {
    debugPrint('[TCP] server closed');
  }

  void _sendAsciiLine(String s) {
    final sock = _sock;
    if (sock == null) return;
    final bytes = ascii.encode('$s\n'); // ВАЖНО: перевод строки!
    try {
      sock.add(bytes);
      unawaited(sock.flush());
      debugPrint('[TCP] => "$s" (${bytes.length}b)');
    } catch (e) {
      debugPrint('[TCP] send error: $e');
      try {
        sock.destroy();
      } catch (_) {}
    }
  }

  void stop() {
    _running = false;
    _hbTimer?.cancel();
    _hbTimer = null;
    unawaited(_lineSub?.cancel());
    try {
      _sock?.destroy();
    } catch (_) {}
    _sock = null;
  }
}
