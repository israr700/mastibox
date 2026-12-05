import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../config.dart';
import 'live.dart';

/// Meme languages (content). The app itself is English.
const kLangList = <(String, String, String, String)>[
  ('en', 'English', 'English', '🌍'),
  ('hi', 'हिन्दी', 'Hindi', '🇮🇳'),
  ('ur', 'اردو', 'Urdu', '🇵🇰'),
  ('ar', 'العربية', 'Arabic', '🇸🇦'),
  ('es', 'Español', 'Spanish', '🇪🇸'),
  ('pt', 'Português', 'Portuguese', '🇧🇷'),
  ('id', 'Indonesia', 'Indonesian', '🇮🇩'),
  ('bn', 'বাংলা', 'Bengali', '🇧🇩'),
  ('tr', 'Türkçe', 'Turkish', '🇹🇷'),
  ('fr', 'Français', 'French', '🇫🇷'),
];

int _i(dynamic v) => v is num ? v.toInt() : 0;

/// 3D images already inside the app for the starter categories
const _assetCats = {'funny', 'dosti', 'love', 'reactions', 'birthday', 'eid', 'cricket', 'office', 'school', 'shaadi'};

class Category {
  final String id;
  final Map<String, String> name; // en / ur / hi
  final String? image; // local asset
  final String imageUrl; // uploaded by admin
  final String emoji;
  final Color color;
  final int order;
  Category(this.id, this.name, this.emoji, this.color, {this.image, this.imageUrl = '', this.order = 0});

  factory Category.fromDoc(String id, Map<String, dynamic> d) {
    final asset = (d['asset'] ?? '') as String;
    final key = asset.startsWith('cat_') ? asset.substring(4) : asset;
    return Category(
      id,
      {'en': (d['en'] ?? id) as String, 'ur': (d['ur'] ?? '') as String, 'hi': (d['hi'] ?? '') as String},
      (d['emoji'] ?? '😂') as String,
      Color(_i(d['color']) == 0 ? 0xFFC8F560 : _i(d['color'])),
      image: _assetCats.contains(key) ? 'assets/images/cat_$key.webp' : null,
      imageUrl: (d['imageUrl'] ?? '') as String,
      order: _i(d['order']),
    );
  }

  bool get hasImage => imageUrl.isNotEmpty || image != null;
}

/// Category picture: uploaded image, else the built-in 3D image, else the emoji
Widget catImg(Category c, {double? width, double? height, BoxFit fit = BoxFit.contain}) {
  final emoji = Center(child: Text(c.emoji, style: TextStyle(fontSize: (width ?? 60) * .6)));
  if (c.imageUrl.isNotEmpty) {
    return Image.network(c.imageUrl, width: width, height: height, fit: fit, errorBuilder: (_, __, ___) => emoji);
  }
  if (c.image != null) return Image.asset(c.image!, width: width, height: height, fit: fit);
  return SizedBox(width: width, height: height, child: emoji);
}

class Meme {
  final String id, title, lang, cat, url, emoji, thumb, type, publicId;
  final int likes, views, shares, sec;
  final bool featured, sound;
  final DateTime created;
  final Color c1, c2;
  Meme({
    required this.id,
    required this.title,
    required this.lang,
    required this.cat,
    required this.likes,
    required this.views,
    required this.sec,
    required this.url,
    required this.emoji,
    required this.c1,
    required this.c2,
    this.thumb = '',
    this.type = 'video',
    this.publicId = '',
    this.shares = 0,
    this.featured = false,
    this.sound = false,
    DateTime? created,
  }) : created = created ?? DateTime.now();

  factory Meme.fromDoc(String id, Map<String, dynamic> d) {
    final cat = (d['cat'] ?? '') as String;
    final c = catOf(cat).color;
    return Meme(
      id: id,
      title: (d['title'] ?? '') as String,
      lang: (d['lang'] ?? 'en') as String,
      cat: cat,
      likes: _i(d['likes']),
      views: _i(d['views']),
      shares: _i(d['shares']),
      sec: _i(d['sec']),
      url: (d['url'] ?? '') as String,
      emoji: (d['emoji'] ?? '😂') as String,
      thumb: (d['thumb'] ?? '') as String,
      type: (d['type'] ?? 'video') as String,
      publicId: (d['publicId'] ?? '') as String,
      featured: d['featured'] == true,
      sound: d['sound'] == true,
      created: (d['createdAt'] as Timestamp?)?.toDate(),
      c1: c,
      c2: Color.lerp(c, Colors.black, .45)!,
    );
  }

  bool get isVideo => type == 'video';
  bool get isNew => DateTime.now().difference(created).inDays < 3;

  /// Lighter video for phones (Cloudinary resizes on the fly)
  String get playUrl => isVideo && publicId.isNotEmpty
      ? 'https://res.cloudinary.com/$kCloudName/video/upload/q_auto,w_720,c_limit/$publicId.mp4'
      : url;
}

class Sticker {
  final String id, publicId, url, emoji;
  final String? image; // kept for old widgets – always null now
  final String caption;
  const Sticker(this.id, {this.publicId = '', this.url = '', this.emoji = '😂', this.image, this.caption = ''});

  String _t(String tr, String fmt) => 'https://res.cloudinary.com/$kCloudName/image/upload/$tr/$publicId.$fmt';
  String get preview => publicId.isEmpty ? url : _t('c_pad,w_256,h_256,b_transparent,q_auto', 'webp');
  String webp(int q) => _t('c_pad,w_512,h_512,b_transparent,q_$q', 'webp');
}

class StickerPack {
  final String id, name, author, tray;
  final Color color;
  final bool animated;
  final int downloads, order;
  final List<Sticker> stickers;
  StickerPack(this.id, this.name, this.color, this.stickers,
      {this.author = 'Memzy', this.animated = false, this.downloads = 0, this.order = 0, this.tray = ''});

  factory StickerPack.fromDoc(String id, Map<String, dynamic> d) {
    final list = ((d['stickers'] as List?) ?? []);
    final st = <Sticker>[];
    for (var i = 0; i < list.length; i++) {
      final m = Map<String, dynamic>.from(list[i] as Map);
      st.add(Sticker('$id-$i', publicId: (m['publicId'] ?? '') as String, url: (m['url'] ?? '') as String, emoji: (m['emoji'] ?? '😂') as String));
    }
    return StickerPack(id, (d['name'] ?? '') as String, Color(_i(d['color']) == 0 ? 0xFFC8F560 : _i(d['color'])), st,
        author: (d['author'] ?? 'Memzy') as String,
        animated: d['animated'] == true,
        downloads: _i(d['downloads']),
        order: _i(d['order']),
        tray: (d['tray'] ?? '') as String);
  }

  /// changes whenever the pack's stickers change (WhatsApp re-reads it then)
  String get version => stickers.map((s) => s.publicId).join().hashCode.toUnsigned(31).toString();
  String get trayUrl {
    final pid = tray.isNotEmpty ? tray : (stickers.isEmpty ? '' : stickers.first.publicId);
    return 'https://res.cloudinary.com/$kCloudName/image/upload/c_pad,w_96,h_96,b_transparent/$pid.png';
  }
}

// ── live lists (from Firebase) ──
List<Category> get kCategories => Live.I.cats;
List<Meme> get kMemes => Live.I.memes;
List<Meme> get kSounds => Live.I.sounds;
List<StickerPack> get kPacks => Live.I.packs;

final _fallback = Category('other', {'en': 'Other'}, '😂', const Color(0xFFC8F560));
Category catOf(String id) {
  for (final c in Live.I.cats) {
    if (c.id == id) return c;
  }
  for (final c in Live.I.allCats) {
    if (c.id == id) return c;
  }
  return _fallback;
}
