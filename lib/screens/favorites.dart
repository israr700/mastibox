import 'package:flutter/material.dart';
import '../data/content.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'reels.dart';
import 'stickers.dart';

/// Saved memes, liked memes and saved sticker packs
class FavoritesTab extends StatefulWidget {
  const FavoritesTab({super.key});
  @override
  State<FavoritesTab> createState() => _FavoritesTabState();
}

class _FavoritesTabState extends State<FavoritesTab> {
  int _t = 0;

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final saved = kMemes.where((m) => s.favMemes.contains(m.id)).toList();
    final liked = kMemes.where((m) => s.liked.contains(m.id)).toList();
    final packs = kPacks.where((p) => s.favPacks.contains(p.id)).toList();
    final tabs = [(tr('Saved'), saved.length, '🔖'), (tr('Liked'), liked.length, '❤️'), (tr('Stickers'), packs.length, '😜')];
    final list = _t == 0 ? saved : liked;
    return SafeArea(
      bottom: false,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: FadeSlide(child: Text(tr('My collection'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: M.ink))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Pressable(
                    onTap: () => setState(() => _t = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: _t == i ? M.limeGrad : null,
                        color: _t == i ? null : M.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _t == i ? Colors.transparent : M.line),
                      ),
                      child: Column(children: [
                        Text(tabs[i].$3, style: const TextStyle(fontSize: 20)),
                        Text('${tabs[i].$1} (${tabs[i].$2})',
                            style: TextStyle(color: _t == i ? M.night : M.ink, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: KeyedSubtree(
              key: ValueKey(_t),
              child: _t == 2
                  ? (packs.isEmpty
                      ? SingleChildScrollView(child: EmptyState(pose: 'search', title: tr('No sticker packs saved'), text: tr('Open a pack and tap the bookmark icon.')))
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 130),
                          children: [
                            for (final p in packs)
                              Pressable(
                                onTap: () => Navigator.push(context, smooth(PackScreen(pack: p))),
                                child: CardBox(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  child: Row(children: [
                                    StickerView(p.stickers.first, size: 56),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(p.name, style: TextStyle(fontWeight: FontWeight.w700, color: M.ink))),
                                    Icon(Icons.chevron_right_rounded, color: M.muted),
                                  ]),
                                ),
                              ),
                          ],
                        ))
                  : (list.isEmpty
                      ? SingleChildScrollView(
                          child: EmptyState(
                            pose: _t == 0 ? 'sleep' : 'heart',
                            title: _t == 0 ? tr('Nothing saved yet') : tr('No liked memes yet'),
                            text: _t == 0 ? tr('Tap the bookmark on any meme to keep it here.') : tr('Double-tap a meme to like it.'),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 130),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .78),
                          itemCount: list.length,
                          itemBuilder: (_, i) => FadeSlide(
                            delay: 40 * (i < 10 ? i : 10),
                            child: MemeTile(meme: list[i], onTap: () => Navigator.push(context, smooth(ReelsView(memes: list, start: i)))),
                          ),
                        )),
            ),
          ),
        ),
      ]),
    );
  }
}
