import 'package:flutter/services.dart';

/// Мост Flutter ↔ Kotlin (канал rc.native).
/// Kotlin-часть ты уже добавил в RcNative.kt.
class RcBridge {
  static const _ch = MethodChannel('rc.native');

  /// Запускаем MJPEG-видео. Возвращает textureId.
  static Future<int?> startVideo({
    required String url,
    int width = 1280,
    int height = 720,
  }) async {
    final id = await _ch.invokeMethod('startVideo', {
      'url': url,
      'width': width,
      'height': height,
    });
    return id as int?;
  }

  /// Останавливаем видео и освобождаем ресурсы.
  static Future<void> stopVideo() => _ch.invokeMethod('stopVideo');

  /// Отправка дискретных команд по UDP: left/right/up/down (0/1).
  static Future<void> sendControl({
    required String host,
    required int port,
    int left = 0,
    int right = 0,
    int up = 0,
    int down = 0,
  }) async {
    await _ch.invokeMethod('sendControl', {
      'host': host,
      'port': port,
      'left': left,
      'right': right,
      'up': up,
      'down': down,
    });
  }
}
