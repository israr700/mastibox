import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/content.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

/// Sticker packs
class StickersTab extends StatelessWidget {
  const StickersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(0, 14, 0, 130), physics: const BouncingScrollPhysics(), children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FadeSlide(child: Text(tr('Stickers'), style: TextStyle(letterSpacing: -.8, fontSize: 30, fontWeight: FontWeight.w800, color: M.ink))),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FadeSlide(delay: 50, child: Text(tr('Add a pack to WhatsApp with one tap'), style: TextStyle(color: M.sub))),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: 100,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2B3A12), Color(0xFF17181F)]),
              border: Border.all(color: M.lime.withValues(alpha: .35)),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tag(tr('NEW'), fg: M.night, bg: M.lime),
                  const SizedBox(height: 8),
                  Text(tr('Make your own sticker'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(tr('Turn any photo into a WhatsApp sticker.'), style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  const SizedBox(height: 12),
                  Pressable(
                    onTap: () => snack(context, tr('Sticker maker comes with the next update')),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(color: M.lime, borderRadius: BorderRadius.circular(20)),
                      child: Text(tr('Try it'), style: const TextStyle(color: M.night, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ]),
              ),
              const Mascot('heart', size: 100),
            ]),
          ),
        ),
        const SizedBox(height: 22),
        for (var i = 0; i < kPacks.length; i++)
          FadeSlide(delay: 150 + i * 70, child: _PackCard(pack: kPacks[i], added: s.addedPacks.contains(kPacks[i].id))),
      ]),
    );
  }
}

class _PackCard extends StatelessWidget {
  final StickerPack pack;
  final bool added;
  const _PackCard({required this.pack, required this.added});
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
              if (pack.animated) ...[Tag(tr('Animated'), fg: M.night, bg: M.orange, icon: Icons.auto_awesome_rounded), const SizedBox(width: 6)],
              Text('${pack.stickers.length}', style: TextStyle(color: M.sub, fontWeight: FontWeight.w600)),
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

/// "Add to WhatsApp" button with a little celebration
class AddButton extends StatelessWidget {
  final StickerPack pack;
  final bool compact;
  const AddButton({super.key, required this.pack, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final added = Store.I.addedPacks.contains(pack.id);
    return Pressable(
      onTap: () {
        HapticFeedback.mediumImpact();
        Store.I.addedPacks.add(pack.id);
        Store.I.save();
        snack(context, tr('Demo: real "Add to WhatsApp" is connected in the Firebase step'));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18, vertical: compact ? 10 : 14),
        decoration: BoxDecoration(
          color: added ? M.whatsapp.withValues(alpha: .14) : M.whatsapp,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(added ? Icons.check_rounded : Icons.add_rounded, color: added ? M.whatsapp : Colors.white, size: 20),
          if (!compact || !added) ...[
            const SizedBox(width: 4),
            Text(added ? tr('Added') : (compact ? tr('Add') : tr('Add to WhatsApp')),
                style: TextStyle(color: added ? M.whatsapp : Colors.white, fontWeight: FontWeight.w700)),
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
                  delay: 40 * i,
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
    final key = GlobalKey();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 20),
          RepaintBoundary(
            key: key,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: .4, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: StickerView(st, size: 200),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: BigButton(tr('Send on WhatsApp'), icon: Icons.chat_rounded, gradient: const LinearGradient(colors: [Color(0xFF4BE07F), M.whatsapp]), fg: Colors.white,
                onTap: () => _send(c, key)),
          ),
        ]),
      ),
    );
  }

  /// Captures the sticker as a PNG and opens the share sheet
  Future<void> _send(BuildContext context, GlobalKey key) async {
    try {
      final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 2.56);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/sticker_${DateTime.now().millisecondsSinceEpoch}.png');
      await f.writeAsBytes(data!.buffer.asUint8List());
      await Share.shareXFiles([XFile(f.path, mimeType: 'image/png')]);
    } catch (e) {
      if (context.mounted) snack(context, '$e');
    }
  }
}
