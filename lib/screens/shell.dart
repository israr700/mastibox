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
          ReelsView(key: ValueKey('reels${Store.I.memes.length}'), memes: Store.I.trending, embedded: true),
          // ignore: prefer_const_constructors
          StickersTab(),
          // ignore: prefer_const_constructors
          FavoritesTab(),
          // ignore: prefer_const_constructors
          SettingsTab(),
        ];
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (reels || !M.light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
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
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom + 10),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: reels ? Colors.black.withValues(alpha: .6) : (M.light ? M.night : const Color(0xFF1B1D25)),
          borderRadius: BorderRadius.circular(33),
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: LayoutBuilder(builder: (_, box) {
          final n = _icons.length;
          final selW = box.maxWidth * .36;
          final otherW = (box.maxWidth - selW) / (n - 1);
          double left = 0;
          for (var i = 0; i < _tab; i++) {
            left += otherW;
          }
          return Stack(children: [
            // sliding lime pill behind the active tab
            AnimatedPositioned(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutBack,
              left: left + 4,
              top: 9,
              width: selW - 8,
              height: 48,
              child: Container(
                decoration: BoxDecoration(color: M.lime, borderRadius: BorderRadius.circular(24), boxShadow: M.glow(M.lime, .45, 16)),
              ),
            ),
            Row(children: [for (var i = 0; i < n; i++) _item(i, i == _tab ? selW : otherW)]),
          ]);
        }),
      ),
    );
  }

  Widget _item(int i, double width) {
    final sel = _tab == i;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      width: width,
      height: 66,
      child: Pressable(
        onTap: () => go(i),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AnimatedScale(
                  scale: sel ? 1.08 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(_icons[i], size: 23, color: sel ? M.night : Colors.white.withValues(alpha: .55)),
                ),
                if (sel) ...[
                  const SizedBox(width: 6),
                  Text(tr(_labels[i]), maxLines: 1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: M.night)),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
