import 'package:flutter/material.dart';
import '../data/content.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'home.dart' show CategoryChip;
import 'reels.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _c = TextEditingController();
  String _q = '';

  static const _ideas = ['exam', 'shaadi', 'boss', 'cricket', 'ammi', 'Monday', 'दोस्त', 'diet'];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _set(String v) {
    _c.text = v;
    setState(() => _q = v);
    Store.I.addSearch(v);
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final res = s.search(_q);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: TextField(
            controller: _c,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _q = v),
            onSubmitted: (v) => Store.I.addSearch(v),
            decoration: InputDecoration(
              hintText: tr('Search memes'),
              prefixIcon: const Icon(Icons.search_rounded, color: M.coral),
              suffixIcon: _q.isEmpty ? null : IconButton(onPressed: () => _set(''), icon: const Icon(Icons.close_rounded)),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: _q.trim().isEmpty
          ? ListView(padding: const EdgeInsets.fromLTRB(0, 10, 0, 30), children: [
              if (s.searches.isNotEmpty) ...[
                SectionTitle(tr('Recent searches'), emoji: '🕘'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [for (final q in s.searches) _pill(q, Icons.history_rounded)]),
                ),
                const SizedBox(height: 22),
              ],
              SectionTitle(tr('Popular searches'), emoji: '🔥'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Wrap(spacing: 8, runSpacing: 8, children: [for (final q in _ideas) _pill(q, Icons.trending_up_rounded)]),
              ),
              const SizedBox(height: 22),
              SectionTitle(tr('Categories'), emoji: '🗂️'),
              SizedBox(
                height: 118,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [for (final c in kCategories) CategoryChip(cat: c)],
                ),
              ),
            ])
          : res.isEmpty
              ? SingleChildScrollView(child: EmptyState(title: tr('Nothing found'), text: tr('Try another word, like "exam" or "shaadi".')))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .78),
                  itemCount: res.length,
                  itemBuilder: (_, i) => FadeSlide(
                    key: ValueKey('$_q${res[i].id}'),
                    delay: 40 * (i < 10 ? i : 10),
                    child: MemeTile(meme: res[i], onTap: () => Navigator.push(context, smooth(ReelsView(memes: res, start: i)))),
                  ),
                ),
    );
  }

  Widget _pill(String q, IconData icon) => Pressable(
        onTap: () => _set(q),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: M.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: M.coral),
            const SizedBox(width: 6),
            Text(q, style: TextStyle(color: M.ink, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}
