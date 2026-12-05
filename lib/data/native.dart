import 'package:flutter/services.dart';

/// Small bridge to Android code in MainActivity.kt (WhatsApp, stickers, notifications)
class Native {
  static const _c = MethodChannel('memzy/native');

  static Future<bool> shareToWhatsApp(String path, String mime, String text) async {
    try {
      return await _c.invokeMethod<bool>('shareWhatsApp', {'path': path, 'mime': mime, 'text': text}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String> stickerDir() async => await _c.invokeMethod<String>('stickerDir') ?? '';

  /// 0 = opened WhatsApp, 1 = WhatsApp not installed
  static Future<int> addStickerPack(String id, String name) async {
    try {
      return await _c.invokeMethod<int>('addStickerPack', {'id': id, 'name': name}) ?? 1;
    } catch (_) {
      return 1;
    }
  }

  static Future<void> notify(int id, String title, String body) async {
    try {
      await _c.invokeMethod('notify', {'id': id, 'title': title, 'body': body});
    } catch (_) {}
  }

  static Future<void> askNotifyPermission() async {
    try {
      await _c.invokeMethod('askNotify');
    } catch (_) {}
  }
}
