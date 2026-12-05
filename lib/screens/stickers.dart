import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../config.dart';
import '../data/content.dart';
import '../data/live.dart';
import '../data/native.dart';
import '../data/stickers_install.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'reels.dart';

/// Stickers tab: Sound stickers (short meme clips) + WhatsApp sticker packs
class StickersTab extends StatefulWidget {
  const StickersTab({super.key});
  @override
  State<StickersTab> createState() => _StickersTabState();
}

class _StickersTabState extends State<StickersTab> {
  int _seg = 0;
  String _cat = '';

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final sounds = s.sounds;
    final soundCats = kCategories.where((c) => sounds.any((m) => m.cat == c.id)).toList();
    final shown = _cat.isEmpty ? sounds : sounds.where((m) => m.cat == _cat).toList();
    return SafeArea(
      bottom: false,
      child: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: FadeSlide(child: Text('Stickers', style: TextStyle(letterSpacing: -.8, fontSize: 30, fontWeight: FontWeight.w800, color: M.ink))),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Text(_seg == 0 ? 'Funny clips for WhatsApp sound stickers' : 'Add a pack to WhatsApp with one tap', style: TextStyle(color: M.sub)),
          ),
        ),
        SliverToBoxAdapter(child: _segments(sounds.length, kPacks.length)),
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
        if (_seg == 0) ...[
          if (soundCats.length > 1)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 42,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  _chip('All', _cat.isEmpty, () => setState(() => _cat = '')),
                  for (final c in soundCats) _chip('${c.emoji} ${c.name['en']}', _cat == c.id, () => setState(() => _cat = c.id)),
                ]),
              ),
            ),
          if (shown.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(pose: 'phone', title: 'Sound stickers are coming', text: 'New sound clips are added often. Check back soon!'),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: .78),
                itemCount: shown.length,
                itemBuilder: (_, i) => FadeSlide(
                  delay: 30 * (i < 9 ? i : 9),
                  child: _SoundTile(meme: shown[i], onTap: () => Navigator.push(context, smooth(SoundStickerScreen(list: shown, start: i)))),
                ),
              ),
            ),
        ] else ...[
          if (kPacks.isEmpty)
            SliverToBoxAdapter(child: EmptyState(pose: 'heart', title: 'Sticker packs are coming', text: 'New packs are added often. Check back soon!'))
          else
            SliverList.builder(
              itemCount: kPacks.length,
              itemBuilder: (_, i) => FadeSlide(delay: 60 * (i < 6 ? i : 6), child: _PackCard(pack: kPacks[i])),
            ),
        ],
        SliverToBoxAdapter(child: SizedBox(height: 130 + MediaQuery.of(context).padding.bottom)),
      ]),
    );
  }

  Widget _segments(int a, int b) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: M.line)),
          child: Row(children: [
            for (final (i, label) in [(0, '🔊 Sound stickers'), (1, '😜 Sticker packs')])
              Expanded(
                child: Pressable(
                  onTap: () => setState(() => _seg = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _seg == i ? M.lime : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                    child: Text('$label ${i == 0 ? a : b}',
                        maxLines: 1, style: TextStyle(color: _seg == i ? M.night : M.ink, fontWeight: FontWeight.w800, fontSize: 13.5)),
                  ),
                ),
              ),
          ]),
        ),
      );

  Widget _chip(String t, bool sel, VoidCallback onTap) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: sel ? M.lime : M.card, borderRadius: BorderRadius.circular(21), border: Border.all(color: sel ? M.lime : M.line)),
            child: Text(t, style: TextStyle(color: sel ? M.night : M.ink, fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ),
      );
}

class _SoundTile extends StatelessWidget {
  final Meme meme;
  final VoidCallback onTap;
  const _SoundTile({required this.meme, required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        scale: .95,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(fit: StackFit.expand, children: [
            MemeCover(meme: meme, iconScale: .55),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: M.lime, shape: BoxShape.circle, boxShadow: M.glow(M.lime, .5, 12)),
                child: const Icon(Icons.volume_up_rounded, color: M.night, size: 16),
              ),
            ),
          ]),
        ),
      );
}

/// Plays a sound sticker clip; send it, or save it to make a WhatsApp sound sticker
class SoundStickerScreen extends StatefulWidget {
  final List<Meme> list;
  final int start;
  const SoundStickerScreen({super.key, required this.list, this.start = 0});
  @override
  State<SoundStickerScreen> createState() => _SoundStickerScreenState();
}

class _SoundStickerScreenState extends State<SoundStickerScreen> {
  late final PageController _pc = PageController(initialPage: widget.start, viewportFraction: .82);
  late int _i = widget.start;
  VideoPlayerController? _c;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void dispose() {
    _c?.dispose();
    _pc.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    final old = _c;
    _c = null;
    old?.dispose();
    final m = widget.list[_i];
    Live.I.view(m);
    if (!m.isVideo) {
      setState(() {});
      return;
    }
    final c = VideoPlayerController.networkUrl(Uri.parse(m.playUrl));
    _c = c;
    setState(() {});
    try {
      await c.initialize();
      await c.setLooping(true);
      if (!mounted || _c != c) return;
      c.play();
      setState(() {});
    } catch (_) {
      if (mounted) setState(() {});
    }
  }

  Future<void> _save() async {
    final m = widget.list[_i];
    setState(() => _busy = true);
    try {
      final f = await memeFile(m);
      if (!await Gal.hasAccess()) await Gal.requestAccess();
      if (m.isVideo) {
        await Gal.putVideo(f.path, album: 'Memzy');
      } else {
        await Gal.putImage(f.path, album: 'Memzy');
      }
      if (mounted) {
        snack(context, 'Saved to your gallery (Memzy album) ✅');
        _howTo();
      }
    } catch (e) {
      if (mounted) snack(context, 'Could not save. Please allow storage permission and try again.');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _howTo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: M.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            sheetHeader('Make a WhatsApp sound sticker'),
            for (final (n, t) in [
              (1, 'Tap "Save to gallery" here (the clip goes to the Memzy album).'),
              (2, 'Open any chat in WhatsApp and tap the sticker icon 😊.'),
              (3, 'Tap "Create sticker" and pick this clip from your gallery.'),
              (4, 'Tap the sound 🔊 button at the top and keep the clip\'s audio.'),
              (5, 'Send it! Friends tap the sticker to hear the sound.'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: M.lime, shape: BoxShape.circle),
                    child: Text('$n', style: const TextStyle(color: M.night, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t, style: TextStyle(color: M.ink, height: 1.4))),
                ]),
              ),
            Text('Sound stickers are new in WhatsApp and may not be on every phone yet. Keep WhatsApp updated.',
                style: TextStyle(color: M.sub, fontSize: 12, height: 1.4)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.list[_i];
    final c = _c;
    final ready = c != null && c.value.isInitialized;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sound sticker'),
        actions: [IconButton(onPressed: _howTo, icon: Icon(Icons.help_outline_rounded, color: M.ink))],
      ),
      body: Column(children: [
        Expanded(
          child: PageView.builder(
            controller: _pc,
            itemCount: widget.list.length,
            onPageChanged: (i) {
              _i = i;
              _play();
            },
            itemBuilder: (_, i) {
              final mm = widget.list[i];
              final active = i == _i;
              return AnimatedScale(
                scale: active ? 1 : .9,
                duration: const Duration(milliseconds: 250),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Stack(fit: StackFit.expand, children: [
                      MemeCover(meme: mm, showTitle: false, iconScale: .5, showEmoji: false),
                      if (active && !mm.isVideo) Image.network(mm.url, fit: BoxFit.contain),
                      if (active && ready)
                        GestureDetector(
                          onTap: () {
                            c!.value.isPlaying ? c.pause() : c.play();
                            setState(() {});
                          },
                          child: Container(
                            color: Colors.black,
                            child: Center(
                              child: AspectRatio(aspectRatio: c!.value.aspectRatio, child: VideoPlayer(c)),
                            ),
                          ),
                        ),
                      if (active && mm.isVideo && !ready)
                        const Center(child: CircularProgressIndicator(color: M.lime)),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
          child: Text(m.title, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: M.ink, fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, 14 + MediaQuery.of(context).padding.bottom),
          child: Row(children: [
            Expanded(
              child: BigButton('WhatsApp', icon: Icons.chat_rounded, gradient: const LinearGradient(colors: [Color(0xFF4BE07F), M.whatsapp]), fg: Colors.white,
                  onTap: () => shareMeme(context, m, whatsapp: true)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BigButton(_busy ? 'Saving…' : 'Save', icon: Icons.download_rounded, onTap: _busy ? null : _save),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _PackCard extends StatelessWidget {
  final StickerPack pack;
  const _PackCard({required this.pack});
  @override
  Widget build(BuildContext context) => Pressable(
        scale: .98,
        onTap: () => Navigator.push(context, smooth(PackScreen(pack: pack))),
        child: CardBox(
          margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
          padding: const EdgeInsets.all(14),
          radius: 24,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: pack.color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(pack.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: M.ink))),
              Text('${pack.stickers.length} stickers', style: TextStyle(color: M.sub, fontWeight: FontWeight.w600, fontSize: 12)),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              height: 66,
              child: Row(children: [
                for (final st in pack.stickers.take(3))
                  Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: StickerView(st, size: 58)),
                const Spacer(),
                AddButton(pack: pack, compact: true),
              ]),
            ),
          ]),
        ),
      );
}

/// "Add to WhatsApp": downloads the pack and opens WhatsApp's add screen
class AddButton extends StatefulWidget {
  final StickerPack pack;
  final bool compact;
  const AddButton({super.key, required this.pack, this.compact = false});
  @override
  State<AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<AddButton> {
  double? _p;

  Future<void> _add() async {
    if (_p != null) return;
    HapticFeedback.mediumImpact();
    setState(() => _p = 0);
    String? err;
    try {
      err = await StickerInstaller.add(widget.pack, onProgress: (v) {
        if (mounted) setState(() => _p = v);
      });
    } catch (e) {
      err = 'Something went wrong. Please try again.';
    }
    if (!mounted) return;
    setState(() => _p = null);
    if (err != null) {
      snack(context, err);
      return;
    }
    if (!Store.I.addedPacks.contains(widget.pack.id)) Live.I.packAdded(widget.pack);
    Store.I.addedPacks.add(widget.pack.id);
    Store.I.save();
  }

  @override
  Widget build(BuildContext context) {
    final added = Store.I.addedPacks.contains(widget.pack.id);
    final busy = _p != null;
    final compact = widget.compact;
    return Pressable(
      onTap: _add,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18, vertical: compact ? 10 : 14),
        decoration: BoxDecoration(
          color: added && !busy ? M.whatsapp.withValues(alpha: .14) : M.whatsapp,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (busy)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(value: _p == 0 ? null : _p, strokeWidth: 2.4, color: Colors.white),
            )
          else
            Icon(added ? Icons.check_rounded : Icons.add_rounded, color: added ? M.whatsapp : Colors.white, size: 20),
          if (!compact || !added || busy) ...[
            const SizedBox(width: 6),
            Text(busy ? 'Preparing…' : (added ? 'Added · tap to re-add' : (compact ? 'Add' : 'Add to WhatsApp')),
                style: TextStyle(color: added && !busy ? M.whatsapp : Colors.white, fontWeight: FontWeight.w700)),
          ],
        ]),
      ),
    );
  }
}

/// One pack: all stickers, tap to preview and send
class PackScreen extends StatelessWidget {
  final StickerPack pack;
  const PackScreen({super.key, required this.pack});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.I,
      builder: (_, __) {
        final fav = Store.I.favPacks.contains(pack.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(pack.name),
            actions: [
              IconButton(
                onPressed: () => Store.I.toggleFavPack(pack),
                icon: Icon(fav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: fav ? M.limeText : M.ink),
              ),
            ],
          ),
          body: Column(children: [
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12),
                itemCount: pack.stickers.length,
                itemBuilder: (_, i) => FadeSlide(
                  delay: 40 * (i < 12 ? i : 12),
                  from: const Offset(0, .3),
                  child: Pressable(
                    onTap: () => _preview(context, pack.stickers[i]),
                    child: Container(
                      decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: M.line)),
                      alignment: Alignment.center,
                      child: StickerView(pack.stickers[i], size: 84),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 8, 18, 14 + MediaQuery.of(context).padding.bottom),
              child: SizedBox(width: double.infinity, child: AddButton(pack: pack)),
            ),
          ]),
        );
      },
    );
  }

  void _preview(BuildContext context, Sticker st) {
    showModalBottomSheet(
      context: context,
      backgroundColor: M.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 20),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: .4, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: StickerView(st, size: 200),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: BigButton('Send on WhatsApp', icon: Icons.chat_rounded, gradient: const LinearGradient(colors: [Color(0xFF4BE07F), M.whatsapp]), fg: Colors.white,
                onTap: () => _send(c, st)),
          ),
        ]),
      ),
    );
  }

  /// Sends one sticker as a PNG image
  Future<void> _send(BuildContext context, Sticker st) async {
    snack(context, 'Opening WhatsApp…');
    try {
      final url = 'https://res.cloudinary.com/$kCloudName/image/upload/c_pad,w_512,h_512,b_transparent/${st.publicId}.png';
      final r = await http.get(Uri.parse(url));
      if (r.statusCode != 200) throw Exception('download');
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/sticker_${st.publicId.hashCode}.png');
      await f.writeAsBytes(r.bodyBytes);
      if (await Native.shareToWhatsApp(f.path, 'image/png', '')) return;
      await Share.shareXFiles([XFile(f.path, mimeType: 'image/png')]);
    } catch (e) {
      if (context.mounted) snack(context, 'No internet. Please try again.');
    }
  }
}
