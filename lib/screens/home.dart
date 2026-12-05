import 'package:flutter/material.dart';
import '../data/content.dart';
import '../data/live.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'category.dart';
import 'notifications.dart';
import 'reels.dart';
import 'search.dart';

/// Home: greeting, search, mood chips, featured meme, Top 10, categories, fresh memes
class HomeTab extends StatefulWidget {
  final void Function(int) onTab;
  const HomeTab({super.key, required this.onTab});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _pc = PageController(viewportFraction: .86);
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

  void _open(List<Meme> list, Meme m) => Navigator.push(context, smooth(ReelsView(memes: list, start: list.indexOf(m))));

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final trending = s.trending;
    final featured = s.featured;
    final top10 = trending.take(10).toList();
    final fresh = s.fresh;
    final top = MediaQuery.of(context).padding.top;
    return GlowBackground(
      child: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(child: SizedBox(height: top + 12)),
        SliverToBoxAdapter(child: FadeSlide(from: const Offset(0, -.3), child: _topBar())),
        SliverToBoxAdapter(child: FadeSlide(delay: 80, child: _greeting())),
        SliverToBoxAdapter(child: FadeSlide(delay: 140, child: _searchBar())),
        if (Live.I.noticeOn && Live.I.notice.isNotEmpty) SliverToBoxAdapter(child: _notice()),
        if (!Live.I.contentReady)
          const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(60), child: Center(child: CircularProgressIndicator(color: M.lime))))
        else if (s.memes.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              pose: 'sleep',
              title: Live.I.contentError.isNotEmpty ? 'Could not load memes' : 'Memes are on the way',
              text: Live.I.contentError.isNotEmpty ? 'Check your internet connection and open the app again.' : 'New memes are added every day. Check back soon!',
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        SliverToBoxAdapter(child: _moodChips()),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
        if (featured.isNotEmpty) ...[
          SliverToBoxAdapter(child: FadeSlide(delay: 220, child: SectionTitle(tr('Trending now'), emoji: '🔥', onMore: () => widget.onTab(1)))),
          SliverToBoxAdapter(child: FadeSlide(delay: 260, child: _featured(featured))),
          const SliverToBoxAdapter(child: SizedBox(height: 26)),
        ],
        if (s.sounds.isNotEmpty) SliverToBoxAdapter(child: FadeSlide(delay: 280, child: _soundBanner())),
        if (top10.isNotEmpty) ...[
          SliverToBoxAdapter(child: FadeSlide(delay: 300, child: SectionTitle(tr('Top 10 this week'), emoji: '🏆'))),
          SliverToBoxAdapter(child: _top10(top10)),
          const SliverToBoxAdapter(child: SizedBox(height: 26)),
        ],
        SliverToBoxAdapter(child: FadeSlide(delay: 340, child: SectionTitle(tr('Categories'), emoji: '🗂️'))),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.75),
            itemCount: kCategories.length,
            itemBuilder: (_, i) => FadeSlide(delay: 360 + i * 40, child: CategoryCard(cat: kCategories[i])),
          ),
        ),
        if (fresh.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 26)),
          SliverToBoxAdapter(child: SectionTitle(tr('Fresh memes'), emoji: '✨')),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .74),
              itemCount: fresh.length,
              itemBuilder: (_, i) => FadeSlide(delay: 60 * (i < 6 ? i : 6), child: MemeTile(meme: fresh[i], onTap: () => _open(fresh, fresh[i]))),
            ),
          ),
        ],
        SliverToBoxAdapter(child: SizedBox(height: 120 + MediaQuery.of(context).padding.bottom)),
      ]),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/logo.webp', width: 38, height: 38)),
          const SizedBox(width: 10),
          Text('Mem', style: TextStyle(color: M.ink, fontWeight: FontWeight.w800, fontSize: 21, letterSpacing: -.5)),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(color: M.lime, borderRadius: BorderRadius.circular(8)),
            child: const Text('zy', style: TextStyle(color: M.night, fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -.5)),
          ),
          const Spacer(),
          Pressable(
            onTap: () => Navigator.push(context, smooth(const NotificationsScreen())),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: M.card, shape: BoxShape.circle, border: Border.all(color: M.line)),
              child: Stack(alignment: Alignment.center, children: [
                Icon(Icons.notifications_rounded, color: M.ink, size: 23),
                if (Live.I.unreadNotifs > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 17),
                      height: 17,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: M.orange, borderRadius: BorderRadius.circular(9), border: Border.all(color: M.card, width: 2)),
                      child: Text('${Live.I.unreadNotifs > 9 ? '9+' : Live.I.unreadNotifs}',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      );

  Widget _notice() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [M.orange.withValues(alpha: .22), M.lime.withValues(alpha: .12)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: M.orange.withValues(alpha: .35)),
          ),
          child: Row(children: [
            const Text('📣', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(child: Text(Live.I.notice, style: TextStyle(color: M.ink, fontWeight: FontWeight.w600, height: 1.35))),
          ]),
        ),
      );

  Widget _soundBanner() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 26),
        child: Pressable(
          scale: .98,
          onTap: () => widget.onTab(2),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1E3A16), Color(0xFF111A0C)]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: M.lime.withValues(alpha: .35)),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Tag('NEW', fg: M.night, bg: M.lime),
                  const SizedBox(height: 8),
                  const Text('Sound stickers 🔊', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${Store.I.sounds.length} funny clips for WhatsApp sound stickers',
                      style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                ]),
              ),
              const Mascot('phone', size: 80),
            ]),
          ),
        ),
      );

  Widget _greeting() {
    final h = DateTime.now().hour;
    final greet = h < 12 ? tr('Good morning') : (h < 17 ? tr('Good afternoon') : tr('Good evening'));
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 10, 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$greet 👋', style: TextStyle(color: M.sub, fontSize: 14)),
            const SizedBox(height: 2),
            Text(tr('Ready to laugh?'), style: TextStyle(color: M.ink, fontWeight: FontWeight.w800, fontSize: 30, height: 1.1, letterSpacing: -1)),
          ]),
        ),
        const Mascot('laugh', size: 92),
      ]),
    );
  }

  Widget _searchBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Pressable(
          scale: .98,
          onTap: () => Navigator.push(context, smooth(const SearchScreen())),
          child: Container(
            height: 56,
            padding: const EdgeInsets.only(left: 18, right: 6),
            decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(28), border: Border.all(color: M.line), boxShadow: M.light ? M.shadow : null),
            child: Row(children: [
              Icon(Icons.search_rounded, color: M.sub),
              const SizedBox(width: 10),
              Expanded(child: Text(tr('Search memes, e.g. "exam", "monday"'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: M.muted))),
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: M.lime, shape: BoxShape.circle),
                child: const Icon(Icons.tune_rounded, size: 20, color: M.night),
              ),
            ]),
          ),
        ),
      );

  Widget _moodChips() => SizedBox(
        height: 46,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: kCategories.length,
          itemBuilder: (_, i) {
            final c = kCategories[i];
            return FadeSlide(
              delay: 180 + i * 40,
              from: const Offset(.5, 0),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Pressable(
                  onTap: () => Navigator.push(context, smooth(CategoryScreen(cat: c))),
                  child: Container(
                    padding: const EdgeInsetsDirectional.only(start: 5, end: 14),
                    decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(23), border: Border.all(color: M.line)),
                    child: Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(color: c.color.withValues(alpha: .18), shape: BoxShape.circle),
                        child: catImg(c, width: 30, height: 30),
                      ),
                      const SizedBox(width: 8),
                      Text(catName(c), style: TextStyle(color: M.ink, fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _featured(List<Meme> list) => Column(children: [
        SizedBox(
          height: 250,
          child: PageView.builder(
            controller: _pc,
            itemCount: list.length,
            itemBuilder: (_, i) {
              final m = list[i];
              final d = (_page - i).abs().clamp(0.0, 1.0);
              final s = Store.I;
              return Transform.scale(
                scale: 1 - d * .08,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Pressable(
                    scale: .97,
                    onTap: () => _open(list, m),
                    child: Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: M.glow(catOf(m.cat).color, .2 * (1 - d), 26)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(fit: StackFit.expand, children: [
                          MemeCover(meme: m, showTitle: false, iconScale: .42, showEmoji: false),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withValues(alpha: .85)],
                                stops: const [.35, 1],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Tag('#${i + 1} ${tr('Trending')}', fg: M.night, bg: M.lime, icon: Icons.local_fire_department_rounded),
                          ),
                          Positioned(
                            left: 16,
                            right: 80,
                            bottom: 16,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(m.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18, height: 1.2)),
                              const SizedBox(height: 6),
                              Row(children: [
                                const Icon(Icons.favorite_rounded, color: M.heart, size: 15),
                                const SizedBox(width: 4),
                                Text(Store.compact(s.likesOf(m)), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12.5)),
                                const SizedBox(width: 10),
                                const Icon(Icons.visibility_rounded, color: Colors.white54, size: 15),
                                const SizedBox(width: 4),
                                Text(Store.compact(m.views), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12.5)),
                              ]),
                            ]),
                          ),
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(color: M.lime, shape: BoxShape.circle, boxShadow: M.glow(M.lime, .6, 18)),
                              child: const Icon(Icons.play_arrow_rounded, color: M.night, size: 32),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < list.length; i++)
            Builder(builder: (_) {
              final a = (1 - (_page - i).abs()).clamp(0.0, 1.0);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 6 + 16 * a,
                height: 6,
                decoration: BoxDecoration(color: Color.lerp(M.line, M.lime, a), borderRadius: BorderRadius.circular(6)),
              );
            }),
        ]),
      ]);

  /// Netflix-style big rank numbers
  Widget _top10(List<Meme> list) => SizedBox(
        height: 190,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: list.length,
          itemBuilder: (_, i) => FadeSlide(
            delay: 320 + i * 50,
            from: const Offset(.4, 0),
            child: Pressable(
              onTap: () => _open(list, list[i]),
              child: SizedBox(
                width: 168,
                child: Stack(children: [
                  Positioned(
                    left: 0,
                    bottom: -18,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 120,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 3
                          ..color = i < 3 ? M.lime : M.muted,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    width: 112,
                    child: MemeTile(meme: list[i], radius: 18, onTap: () => _open(list, list[i])),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Category card with an overflowing 3D icon
class CategoryCard extends StatelessWidget {
  final Category cat;
  const CategoryCard({super.key, required this.cat});
  @override
  Widget build(BuildContext context) {
    final n = Store.I.byCat(cat.id).length;
    return Pressable(
      scale: .96,
      onTap: () => Navigator.push(context, smooth(CategoryScreen(cat: cat))),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cat.color.withValues(alpha: M.light ? .3 : .22), cat.color.withValues(alpha: M.light ? .08 : .04)],
          ),
          border: Border.all(color: cat.color.withValues(alpha: .3)),
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          PositionedDirectional(
            end: -6,
            bottom: -6,
            child: Hero(
              tag: 'cat${cat.id}',
              child: catImg(cat, width: 78, height: 78),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(catName(cat), style: TextStyle(color: M.ink, fontWeight: FontWeight.w800, fontSize: 16)),
              Text('$n ${tr('memes')}', style: TextStyle(color: M.sub, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      ),
    );
  }
}
