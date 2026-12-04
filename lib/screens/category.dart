import 'package:flutter/material.dart';
import '../data/content.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'reels.dart';

enum _Sort { liked, fresh }

/// All memes of one category, sorted by likes or newest, filtered by language
class CategoryScreen extends StatefulWidget {
  final Category cat;
  const CategoryScreen({super.key, required this.cat});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  _Sort _sort = _Sort.liked;
  String _lang = 'all';

  @override
  Widget build(BuildContext context) {
    final cat = widget.cat;
    return AnimatedBuilder(
      animation: Store.I,
      builder: (_, __) {
        final s = Store.I;
        var list = s.byCat(cat.id);
        if (_lang != 'all') list = list.where((m) => m.lang == _lang).toList();
        if (_sort == _Sort.liked) {
          list.sort((a, b) => s.likesOf(b).compareTo(s.likesOf(a)));
        } else {
          list.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
        }
        return Scaffold(
          body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 220,
              backgroundColor: cat.color,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(catName(cat), style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
                background: Stack(fit: StackFit.expand, children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [cat.color, M.navy]),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 30,
                    child: Hero(
                      tag: 'cat${cat.id}',
                      child: Floaty(
                        child: Container(
                          width: 120,
                          height: 120,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(34)),
                          child: cat.image != null
                              ? Image.asset(cat.image!, fit: BoxFit.cover)
                              : Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 60))),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 60,
                    child: Text('${list.length} ${tr('memes')}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    _chip(tr('Most liked'), _sort == _Sort.liked, () => setState(() => _sort = _Sort.liked), '❤️'),
                    _chip(tr('Newest'), _sort == _Sort.fresh, () => setState(() => _sort = _Sort.fresh), '✨'),
                    Container(width: 1, height: 24, color: M.line, margin: const EdgeInsets.symmetric(horizontal: 8)),
                    _chip(tr('All'), _lang == 'all', () => setState(() => _lang = 'all'), null),
                    for (final l in ['ur', 'hi', 'en'])
                      if (s.memeLangs.contains(l)) _chip(langLabel(l), _lang == l, () => setState(() => _lang = l), null),
                  ]),
                ),
              ),
            ),
            if (list.isEmpty)
              SliverToBoxAdapter(child: EmptyState(title: tr('No memes here yet'), text: tr('New memes are added every day. Check back soon!')))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .78),
                  itemCount: list.length,
                  itemBuilder: (_, i) => FadeSlide(
                    key: ValueKey('${_sort.name}$_lang${list[i].id}'),
                    delay: 40 * (i < 10 ? i : 10),
                    child: MemeTile(meme: list[i], onTap: () => Navigator.push(context, smooth(ReelsView(memes: list, start: i)))),
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap, String? emoji) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: sel ? M.coralGrad : null,
              color: sel ? null : M.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: sel ? Colors.transparent : M.line),
            ),
            child: Text('${emoji ?? ''}${emoji == null ? '' : ' '}$label',
                style: TextStyle(color: sel ? Colors.white : M.ink, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ),
      );
}
