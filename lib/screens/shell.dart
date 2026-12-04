import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import 'favorites.dart';
import 'home.dart';
import 'reels.dart';
import 'settings.dart';
import 'stickers.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  static const _icons = [Icons.home_rounded, Icons.smart_display_rounded, Icons.emoji_emotions_rounded, Icons.bookmark_rounded, Icons.person_rounded];
  static const _labels = ['Home', 'Reels', 'Stickers', 'Saved', 'Me'];

  void go(int i) {
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.I,
      builder: (_, __) {
        final reels = _tab == 1;
        final pages = <Widget>[
          HomeTab(onTab: go),
          ReelsView(memes: Store.I.trending, embedded: true),
          // ignore: prefer_const_constructors
          StickersTab(),
          // ignore: prefer_const_constructors
          FavoritesTab(),
          // ignore: prefer_const_constructors
          SettingsTab(),
        ];
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (reels || _tab == 0 || M.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: reels ? Colors.black : M.bg),
          child: Scaffold(
            extendBody: true,
            backgroundColor: reels ? Colors.black : M.bg,
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              layoutBuilder: (current, previous) => Stack(children: [...previous, if (current != null) current]),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(scale: Tween(begin: .98, end: 1.0).animate(a), child: child),
              ),
              child: KeyedSubtree(
                key: ValueKey(_tab),
                child: ColoredBox(color: reels ? Colors.black : M.bg, child: SizedBox.expand(child: pages[_tab])),
              ),
            ),
            bottomNavigationBar: _nav(reels),
          ),
        );
      },
    );
  }

  Widget _nav(bool reels) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottom + 10),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: reels ? Colors.black.withValues(alpha: .55) : M.navy,
          borderRadius: BorderRadius.circular(26),
          border: reels ? Border.all(color: Colors.white12) : null,
          boxShadow: [BoxShadow(color: M.navy.withValues(alpha: .3), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: Row(children: [for (var i = 0; i < _icons.length; i++) _item(i)]),
      ),
    );
  }

  Widget _item(int i) {
    final sel = _tab == i;
    return Expanded(
      child: Pressable(
        onTap: () => go(i),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            padding: EdgeInsets.symmetric(horizontal: sel ? 14 : 0, vertical: 5),
            decoration: BoxDecoration(gradient: sel ? M.sunGrad : null, borderRadius: BorderRadius.circular(14)),
            child: AnimatedScale(
              scale: sel ? 1.1 : 1,
              duration: const Duration(milliseconds: 250),
              child: Icon(_icons[i], size: 22, color: sel ? M.navy : Colors.white.withValues(alpha: .6)),
            ),
          ),
          const SizedBox(height: 3),
          Text(tr(_labels[i]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: sel ? Colors.white : Colors.white54)),
        ]),
      ),
    );
  }
}
