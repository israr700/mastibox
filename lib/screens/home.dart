import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/content.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'category.dart';
import 'reels.dart';
import 'search.dart';

/// Home: header, search, trending carousel, categories, most liked, new memes
class HomeTab extends StatefulWidget {
  final void Function(int) onTab;
  const HomeTab({super.key, required this.onTab});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _pc = PageController(viewportFraction: .72);
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _open(List<Meme> list, Meme m) {
    Navigator.push(context, smooth(ReelsView(memes: list, start: list.indexOf(m))));
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final trending = s.trending.take(8).toList();
    final fresh = s.fresh;
    final top = s.trending.take(5).toList();
    return CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
      SliverToBoxAdapter(child: _header()),
      SliverToBoxAdapter(child: const SizedBox(height: 22)),
      SliverToBoxAdapter(child: FadeSlide(delay: 150, child: SectionTitle(tr('Trending now'), emoji: '🔥', onMore: () => widget.onTab(1)))),
      SliverToBoxAdapter(
        child: FadeSlide(
          delay: 200,
          child: SizedBox(
            height: 300,
            child: PageView.builder(
              controller: _pc,
              itemCount: trending.length,
              itemBuilder: (_, i) {
                final d = (_page - i).abs().clamp(0.0, 1.0);
                final m = trending[i];
                return Transform.scale(
                  scale: 1 - d * .1,
                  child: Transform.rotate(
                    angle: (_page - i).clamp(-1.0, 1.0) * -.05,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Stack(children: [
                        Positioned.fill(child: MemeTile(meme: m, onTap: () => _open(trending, m))),
                        Positioned(
                          left: 10,
                          bottom: 56,
                          child: Tag('#${i + 1} ${tr('Trending')}', fg: M.navy, bg: M.yellow, icon: Icons.local_fire_department_rounded),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(child: const SizedBox(height: 26)),
      SliverToBoxAdapter(child: FadeSlide(delay: 250, child: SectionTitle(tr('Categories'), emoji: '🗂️'))),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 118,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: kCategories.length,
            itemBuilder: (_, i) => FadeSlide(
              delay: 280 + i * 50,
              from: const Offset(.4, 0),
              child: CategoryChip(cat: kCategories[i]),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(child: const SizedBox(height: 18)),
      SliverToBoxAdapter(child: FadeSlide(delay: 320, child: SectionTitle(tr('Most liked'), emoji: '❤️'))),
      SliverList.builder(
        itemCount: top.length,
        itemBuilder: (_, i) => FadeSlide(delay: 360 + i * 60, child: _rankRow(i, top[i], top)),
      ),
      if (fresh.isNotEmpty) ...[
        SliverToBoxAdapter(child: const SizedBox(height: 16)),
        SliverToBoxAdapter(child: FadeSlide(delay: 400, child: SectionTitle(tr('New memes'), emoji: '✨'))),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .78),
            itemCount: fresh.length,
            itemBuilder: (_, i) => FadeSlide(delay: 440 + i * 50, child: MemeTile(meme: fresh[i], onTap: () => _open(fresh, fresh[i]))),
          ),
        ),
      ],
      SliverToBoxAdapter(child: SizedBox(height: 120 + MediaQuery.of(context).padding.bottom)),
    ]);
  }

  Widget _header() {
    final top = MediaQuery.of(context).padding.top;
    final h = DateTime.now().hour;
    final greet = h < 12 ? tr('Good morning') : (h < 17 ? tr('Good afternoon') : tr('Good evening'));
    return SizedBox(
      height: top + 210,
      child: Stack(children: [
        Positioned.fill(
          bottom: 28,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1.3, end: 1),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Image.asset('assets/images/header_bg.webp', fit: BoxFit.cover),
            ),
          ),
        ),
        Positioned(
          top: top + 14,
          left: 20,
          right: 16,
          child: FadeSlide(
            from: const Offset(0, -.5),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/images/logo.webp', width: 46, height: 46)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$greet 👋', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  Text(tr('Ready to laugh?'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 21)),
                ]),
              ),
              _Wiggle(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    const Text('😂', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Text('${Store.I.memes.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 0,
          child: FadeSlide(
            delay: 100,
            from: const Offset(0, .4),
            child: Pressable(
              scale: .98,
              onTap: () => Navigator.push(context, smooth(const SearchScreen())),
              child: Container(
                height: 58,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(20), boxShadow: M.shadow(.12)),
                child: Row(children: [
                  const Icon(Icons.search_rounded, color: M.coral),
                  const SizedBox(width: 10),
                  Expanded(child: Text(tr('Search memes, e.g. "exam", "shaadi"'), style: TextStyle(color: M.muted))),
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(gradient: M.sunGrad, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.tune_rounded, size: 18, color: M.navy),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _rankRow(int i, Meme m, List<Meme> list) {
    final s = Store.I;
    final c = catOf(m.cat);
    const medals = ['🥇', '🥈', '🥉'];
    return Pressable(
      scale: .98,
      onTap: () => _open(list, m),
      child: CardBox(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        padding: const EdgeInsets.all(10),
        radius: 20,
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 64, height: 64, child: MemeCover(meme: m, emojiSize: 28, showTitle: false))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: M.ink, height: 1.3)),
              const SizedBox(height: 4),
              Row(children: [
                Tag('${c.emoji} ${catName(c)}', fg: M.ink, bg: M.card2),
                const SizedBox(width: 6),
                Tag(langLabel(m.lang), fg: M.coral, bg: M.coralSoft),
              ]),
            ]),
          ),
          Column(children: [
            Text(i < 3 ? medals[i] : '#${i + 1}', style: TextStyle(fontSize: i < 3 ? 22 : 14, fontWeight: FontWeight.w700, color: M.sub)),
            Row(children: [
              const Icon(Icons.favorite_rounded, size: 14, color: M.heart),
              const SizedBox(width: 2),
              Text(Store.compact(s.likesOf(m)), style: TextStyle(fontWeight: FontWeight.w700, color: M.ink, fontSize: 12.5)),
            ]),
          ]),
        ]),
      ),
    );
  }
}

/// Category bubble with its 3D icon (or emoji)
class CategoryChip extends StatelessWidget {
  final Category cat;
  const CategoryChip({super.key, required this.cat});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => Navigator.push(context, smooth(CategoryScreen(cat: cat))),
        child: Container(
          width: 86,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(children: [
            Hero(
              tag: 'cat${cat.id}',
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: M.dark ? .25 : .16),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: cat.color.withValues(alpha: .35)),
                ),
                clipBehavior: Clip.antiAlias,
                child: cat.image != null
                    ? Padding(padding: const EdgeInsets.all(4), child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(cat.image!, fit: BoxFit.cover)))
                    : Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 34))),
              ),
            ),
            const SizedBox(height: 6),
            Text(catName(cat), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: M.ink)),
          ]),
        ),
      );
}

/// Gentle endless wiggle
class _Wiggle extends StatefulWidget {
  final Widget child;
  const _Wiggle({required this.child});
  @override
  State<_Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<_Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = _c.value;
          final a = t < .25 ? math.sin(t / .25 * math.pi * 3) * .12 * (1 - t / .25) : 0.0;
          return Transform.rotate(angle: a, child: child);
        },
      );
}
