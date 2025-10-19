import 'dart:async';
import 'dart:convert';
import 'dart:io';

class TcpClient {
  final String host;
  final int port;
  final Duration keepAliveInterval;

  Socket? _sock;
  Timer? _keep;
  StreamSubscription<List<int>>? _sub;
  bool _running = false;

  bool get isConnected => _sock != null;

  TcpClient(this.host, this.port, {this.keepAliveInterval = const Duration(seconds: 2)});

  Future<void> start({
    void Function()? onConnected,
    void Function()? onDisconnected,
    void Function(String cmd)? onCommand,
  }) async {
    _running = true;

    while (_running) {
      try {
        final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 3));
        _sock = socket;
        onConnected?.call();

        // слушаем ответы (команды разделяются символом '|')
        _sub = socket.listen((data) {
          final s = utf8.decode(data);
          for (final part in s.split('|')) {
            if (part.isNotEmpty && part != 'KEEP_ALIVE') {
              onCommand?.call(part);
            }
          }
        }, onDone: () => _handleDisconnect(onDisconnected),
           onError: (_) => _handleDisconnect(onDisconnected));

        // первый и периодический KEEP_ALIVE
        _sendLine('KEEP_ALIVE');
        _keep = Timer.periodic(keepAliveInterval, (_) => _sendLine('KEEP_ALIVE'));

        // ждём завершения соединения
        await _sub!.asFuture<void>();
      } catch (_) {
        await Future.delayed(const Duration(milliseconds: 800));
      }
    }
  }

  void _sendLine(String s) {
    final sock = _sock;
    if (sock == null) return;
    // на сервере парсер ждёт разделитель '|'
    sock.add(utf8.encode('$s|'));
  }

  void stop() {
    _running = false;
    _cleanup();
  }

  void _handleDisconnect(void Function()? onDisconnected) {
    onDisconnected?.call();
    _cleanup();
  }

  void _cleanup() {
    _keep?.cancel(); _keep = null;
    _sub?.cancel();  _sub = null;
    try { _sock?.destroy(); } catch (_) {}
    _sock = null;
  }
}
