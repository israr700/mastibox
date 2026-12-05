import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'content.dart';
import 'native.dart';

/// Downloads a pack in WhatsApp's format (512x512 WebP, 96x96 tray) and asks WhatsApp to add it.
class StickerInstaller {
  /// Returns null on success, or an error message.
  static Future<String?> add(StickerPack p, {void Function(double)? onProgress}) async {
    final root = await Native.stickerDir();
    if (root.isEmpty) return 'Could not prepare stickers';
    final dir = Directory('$root/${p.id}');
    if (await dir.exists()) await dir.delete(recursive: true);
    await dir.create(recursive: true);

    final tray = await http.get(Uri.parse(p.trayUrl));
    if (tray.statusCode != 200) return 'No internet. Please try again.';
    await File('${dir.path}/tray.png').writeAsBytes(tray.bodyBytes);

    final items = <Map<String, dynamic>>[];
    for (var i = 0; i < p.stickers.length; i++) {
      final st = p.stickers[i];
      List<int>? bytes;
      for (final q in [75, 55, 35]) {
        final r = await http.get(Uri.parse(st.webp(q)));
        if (r.statusCode != 200) return 'No internet. Please try again.';
        bytes = r.bodyBytes;
        if (bytes.length < 100 * 1024) break; // WhatsApp limit for static stickers
      }
      final name = 's$i.webp';
      await File('${dir.path}/$name').writeAsBytes(bytes!);
      items.add({'file': name, 'emoji': st.emoji.isEmpty ? '😂' : st.emoji});
      onProgress?.call((i + 1) / p.stickers.length);
    }

    // contents.json keeps every pack the user added (WhatsApp may re-read them later)
    final f = File('$root/contents.json');
    var packs = <dynamic>[];
    try {
      if (await f.exists()) packs = (jsonDecode(await f.readAsString())['packs'] as List?) ?? [];
    } catch (_) {}
    packs.removeWhere((e) => (e as Map)['id'] == p.id);
    packs.add({'id': p.id, 'name': p.name, 'publisher': p.author, 'tray': 'tray.png', 'version': p.version, 'stickers': items});
    await f.writeAsString(jsonEncode({'packs': packs}));

    final res = await Native.addStickerPack(p.id, p.name);
    if (res == 1) return 'WhatsApp is not installed on this phone.';
    return null;
  }
}
