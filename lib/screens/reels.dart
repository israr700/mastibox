import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../data/content.dart';
import '../data/live.dart';
import '../data/native.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

String _ext(Meme m) => m.isVideo ? 'mp4' : (m.type == 'gif' ? 'gif' : 'jpg');
String memeMime(Meme m) => m.isVideo ? 'video/mp4' : (m.type == 'gif' ? 'image/gif' : 'image/jpeg');

/// Downloads a meme once (cached) and returns the local file
Future<File> memeFile(Meme m) async {
  final dir = await getTemporaryDirectory();
  final f = File('${dir.path}/memzy_${m.id}.${_ext(m)}');
  if (await f.exists() && await f.length() > 1000) return f;
  final r = await http.get(Uri.parse(m.isVideo ? m.playUrl : m.url));
  if (r.statusCode != 200) throw Exception('Download failed (${r.statusCode})');
  await f.writeAsBytes(r.bodyBytes);
  return f;
}

const kShareText = 'Get Memzy for the funniest memes & WhatsApp stickers!';

Future<void> shareMeme(BuildContext context, Meme m, {bool whatsapp = false}) async {
  snack(context, whatsapp ? 'Opening WhatsApp…' : 'Preparing…');
  try {
    final f = await memeFile(m);
    Live.I.shared(m);
    if (whatsapp && await Native.shareToWhatsApp(f.path, memeMime(m), '${m.title} 😂')) return;
    await Share.shareXFiles([XFile(f.path, mimeType: memeMime(m))], text: '${m.title} 😂\n$kShareText');
  } catch (e) {
    if (context.mounted) snack(context, 'No internet. Please try again.');
  }
}

Future<void> reportSheet(BuildContext context, Meme m) async {
  const reasons = ['Not funny / spam', 'Offensive or hateful', 'Copyright problem', 'Video not working', 'Other'];
  final r = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: M.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHeader('Report this meme'),
        for (final x in reasons)
          ListTile(
            leading: Icon(Icons.flag_rounded, color: M.orange),
            title: Text(x, style: TextStyle(color: M.ink, fontWeight: FontWeight.w600)),
            onTap: () => Navigator.pop(context, x),
          ),
        const SizedBox(height: 10),
      ]),
    ),
  );
  if (r == null) return;
  try {
    await Live.I.reportMeme(m, r);
    if (context.mounted) snack(context, 'Thanks! Our team will check it.');
  } catch (_) {
    if (context.mounted) snack(context, 'Could not send. Please try again.');
  }
}

/// Full-screen vertical meme player (like Reels / Shorts)
class ReelsView extends StatefulWidget {
  final List<Meme> memes;
  final int start;
  final bool embedded; // inside the bottom-nav tab (no back button)
  const ReelsView({super.key, required this.memes, this.start = 0, this.embedded = false});
  @override
  State<ReelsView> createState() => _ReelsViewState();
}

class _ReelsViewState extends State<ReelsView> {
  late final List<Meme> _list = List.of(widget.memes);
  late int _index = math.min(math.max(widget.start, 0), math.max(0, _list.length - 1));
  late final PageController _pc = PageController(initialPage: _index);
  final Map<int, VideoPlayerController> _ctrl = {};
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _prepare(_index);
    if (_list.isNotEmpty) Live.I.view(_list[_index]);
  }

  @override
  void dispose() {
    for (final c in _ctrl.values) {
      c.dispose();
    }
    _pc.dispose();
    super.dispose();
  }

  Future<void> _load(int i) async {
    if (i < 0 || i >= _list.length || _ctrl.containsKey(i) || !_list[i].isVideo) return;
    final c = VideoPlayerController.networkUrl(Uri.parse(_list[i].playUrl));
    _ctrl[i] = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(_muted ? 0 : 1);
      if (!mounted) return;
      if (i == _index) c.play();
      setState(() {});
    } catch (_) {
      if (mounted) setState(() {});
    }
  }

  void _prepare(int i) {
    _load(i);
    _load(i + 1);
    // free memory: keep only the current, previous and next videos
    for (final k in _ctrl.keys.toList()) {
      if ((k - i).abs() > 1) {
        _ctrl.remove(k)?.dispose();
      }
    }
  }

  void _onPage(int i) {
    _ctrl[_index]?.pause();
    setState(() => _index = i);
    _prepare(i);
    Live.I.view(_list[i]);
    final c = _ctrl[i];
    if (c != null && c.value.isInitialized) {
      c.seekTo(Duration.zero);
      c.play();
    }
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    for (final c in _ctrl.values) {
      c.setVolume(_muted ? 0 : 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_list.isEmpty) {
      return Scaffold(
        backgroundColor: M.bg,
        body: Center(
          child: Live.I.contentReady
              ? EmptyState(pose: 'search', title: 'No memes yet', text: 'New memes are added every day. Check back soon!')
              : const CircularProgressIndicator(color: M.lime),
        ),
      );
    }
    final body = Stack(children: [
      AnimatedBuilder(
        animation: Store.I, // likes / saves update the buttons
        builder: (_, __) => PageView.builder(
          controller: _pc,
          scrollDirection: Axis.vertical,
          itemCount: _list.length,
          onPageChanged: _onPage,
          itemBuilder: (_, i) => _ReelPage(meme: _list[i], controller: _ctrl[i], muted: _muted, onMute: _toggleMute),
        ),
      ),
      Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 8,
        right: 12,
        child: Row(children: [
          if (!widget.embedded)
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white)),
          if (widget.embedded) const SizedBox(width: 10),
          Text(widget.embedded ? tr('Reels') : '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(12)),
            child: Text('${_index + 1}/${_list.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        ]),
      ),
    ]);
    if (widget.embedded) return body;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.black),
      child: Scaffold(backgroundColor: Colors.black, body: body),
    );
  }
}

class _ReelPage extends StatefulWidget {
  final Meme meme;
  final VideoPlayerController? controller;
  final bool muted;
  final VoidCallback onMute;
  const _ReelPage({required this.meme, required this.controller, required this.muted, required this.onMute});
  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> with TickerProviderStateMixin {
  late final AnimationController _heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  late final AnimationController _playIcon = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  Offset _heartAt = Offset.zero;

  @override
  void dispose() {
    _heart.dispose();
    _playIcon.dispose();
    super.dispose();
  }

  void _tap() {
    final c = widget.controller;
    if (c == null || !c.value.isInitialized) return;
    c.value.isPlaying ? c.pause() : c.play();
    _playIcon.forward(from: 0);
    setState(() {});
  }

  void _doubleTap(TapDownDetails d) {
    HapticFeedback.mediumImpact();
    setState(() => _heartAt = d.localPosition);
    _heart.forward(from: 0);
    Store.I.like(widget.meme);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.meme;
    final c = widget.controller;
    final isImg = !m.isVideo;
    final ready = !isImg && c != null && c.value.isInitialized;
    final s = Store.I;
    final liked = s.liked.contains(m.id);
    final fav = s.favMemes.contains(m.id);
    final cat = catOf(m.cat);
    final bottom = MediaQuery.of(context).padding.bottom;
    return GestureDetector(
      onTap: _tap,
      onDoubleTapDown: _doubleTap,
      onDoubleTap: () {},
      child: Stack(fit: StackFit.expand, children: [
        // cover while loading, then the video
        AnimatedOpacity(
          opacity: ready || isImg ? 0 : 1,
          duration: const Duration(milliseconds: 400),
          child: MemeCover(meme: m, showTitle: false, iconScale: .55, showEmoji: false),
        ),
        if (ready)
          FadeSlide(
            from: Offset.zero,
            duration: 400,
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(width: c!.value.size.width, height: c!.value.size.height, child: VideoPlayer(c!)),
              ),
            ),
          ),
        if (isImg)
          Center(
            child: InteractiveViewer(
              child: Image.network(m.url, fit: BoxFit.contain,
                  loadingBuilder: (_, child, p) => p == null ? child : const Center(child: CircularProgressIndicator(color: M.lime)),
                  errorBuilder: (_, __, ___) => Image.asset('assets/images/mascot_sad.webp', width: 150)),
            ),
          )
        else if (!ready && c != null && c.value.hasError)
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Image.asset('assets/images/mascot_sad.webp', width: 150),
              const SizedBox(height: 8),
              Text(tr('Could not load this video'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              Text(tr('Check your internet and swipe again.'), style: const TextStyle(color: Colors.white60, fontSize: 12.5)),
            ]),
          )
        else if (!ready)
          const Center(child: SizedBox(width: 34, height: 34, child: CircularProgressIndicator(color: M.lime, strokeWidth: 3))),
        // dark fade for text
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, .18, .6, 1],
                colors: [Colors.black.withValues(alpha: .45), Colors.transparent, Colors.transparent, Colors.black.withValues(alpha: .75)],
              ),
            ),
          ),
        ),
        // play / pause flash
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _playIcon,
            builder: (_, __) {
              final t = _playIcon.value;
              if (t == 0 || t == 1) return const SizedBox();
              return Center(
                child: Opacity(
                  opacity: (1 - t).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: .8 + t * .6,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                      child: Icon(ready && c!.value.isPlaying ? Icons.play_arrow_rounded : Icons.pause_rounded, color: Colors.white, size: 46),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // double-tap heart burst
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _heart,
            builder: (_, __) {
              final t = _heart.value;
              if (t == 0 || t == 1) return const SizedBox();
              final scale = Curves.elasticOut.transform((t * 1.6).clamp(0.0, 1.0));
              return Stack(children: [
                Positioned(
                  left: _heartAt.dx - 60,
                  top: _heartAt.dy - 60 - t * 40,
                  child: Opacity(
                    opacity: (1 - (t - .6).clamp(0.0, 1.0) * 2.5).clamp(0.0, 1.0),
                    child: Transform.scale(scale: scale, child: const Icon(Icons.favorite_rounded, color: M.heart, size: 120)),
                  ),
                ),
                for (var k = 0; k < 6; k++)
                  Positioned(
                    left: _heartAt.dx - 10 + math.cos(k * math.pi / 3) * 90 * t,
                    top: _heartAt.dy - 10 + math.sin(k * math.pi / 3) * 90 * t,
                    child: Opacity(opacity: (1 - t).clamp(0.0, 1.0), child: const Text('😂', style: TextStyle(fontSize: 20))),
                  ),
              ]);
            },
          ),
        ),
        // right actions
        Positioned(
          right: 10,
          bottom: bottom + 110,
          child: Column(children: [
            _action(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, Store.compact(s.likesOf(m)), liked ? M.heart : Colors.white,
                () {
              HapticFeedback.lightImpact();
              s.toggleLike(m);
            }, pop: liked),
            _action(fav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, fav ? tr('Saved') : tr('Save'), fav ? M.lime : Colors.white,
                () => s.toggleFav(m), pop: fav),
            _whatsapp(() => shareMeme(context, m, whatsapp: true)),
            _action(Icons.share_rounded, tr('Share'), Colors.white, () => shareMeme(context, m)),
            if (!isImg)
              _action(widget.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, widget.muted ? tr('Muted') : tr('Sound'), Colors.white, widget.onMute),
            _action(Icons.outlined_flag_rounded, 'Report', Colors.white, () => reportSheet(context, m)),
          ]),
        ),
        // bottom info
        Positioned(
          left: 16,
          right: 84,
          bottom: bottom + 104,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Tag('${cat.emoji} ${catName(cat)}', fg: M.night, bg: M.lime),
              const SizedBox(width: 6),
              Tag(langLabel(m.lang), fg: Colors.white, bg: Colors.white24),
            ]),
            const SizedBox(height: 8),
            Text(m.title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700, height: 1.35)),
            const SizedBox(height: 4),
            Text('${Store.compact(m.views)} ${tr('views')}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
        if (ready)
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom + 92,
            child: VideoProgressIndicator(
              c!,
              allowScrubbing: true,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              colors: const VideoProgressColors(playedColor: M.lime, bufferedColor: Colors.white24, backgroundColor: Colors.white10),
            ),
          ),
      ]),
    );
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap, {bool pop = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Pressable(
          scale: .85,
          onTap: onTap,
          child: Column(children: [
            AnimatedScale(
              scale: pop ? 1.15 : 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
                child: Icon(icon, color: color, size: 26),
              ),
            ),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _whatsapp(VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Pressable(
          scale: .85,
          onTap: onTap,
          child: Column(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: M.whatsapp,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: M.whatsapp.withValues(alpha: .5), blurRadius: 16)],
              ),
              child: const Icon(Icons.chat_rounded, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 3),
            const Text('WhatsApp', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}
