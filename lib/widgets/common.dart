import 'package:flutter/material.dart';
import '../data/content.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import 'motion.dart';

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final Color? color;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.margin = EdgeInsets.zero, this.radius = 22, this.color});
  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? M.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: M.line),
          boxShadow: M.shadow(.05),
        ),
        child: child,
      );
}

class BigButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Gradient gradient;
  final Color fg;
  final double height;
  const BigButton(this.label, {super.key, this.icon, this.onTap, this.gradient = M.coralGrad, this.fg = Colors.white, this.height = 56});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: gradient.colors.last.withValues(alpha: .32), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, color: fg, size: 21), const SizedBox(width: 8)],
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 15.5)),
            ),
          ]),
        ),
      );
}

class Tag extends StatelessWidget {
  final String text;
  final Color fg, bg;
  final IconData? icon;
  const Tag(this.text, {super.key, required this.fg, required this.bg, this.icon});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 3)],
          Text(text, style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.w700)),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final String title, text;
  final Widget? action;
  const EmptyState({super.key, required this.title, required this.text, this.action});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(36, 20, 36, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Floaty(child: Image.asset('assets/images/empty.webp', height: 180)),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: M.ink)),
          const SizedBox(height: 6),
          Text(text, textAlign: TextAlign.center, style: TextStyle(color: M.sub, height: 1.5)),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? emoji;
  final VoidCallback? onMore;
  const SectionTitle(this.text, {super.key, this.emoji, this.onMore});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 10, 10),
        child: Row(children: [
          if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 20)), const SizedBox(width: 6)],
          Expanded(child: Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: M.ink))),
          if (onMore != null)
            TextButton(
              onPressed: onMore,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(tr('See all'), style: const TextStyle(color: M.coral, fontWeight: FontWeight.w600)),
                const Icon(Icons.chevron_right_rounded, color: M.coral, size: 18),
              ]),
            ),
        ]),
      );
}

Widget sheetHeader(String title) => Column(children: [
      const SizedBox(height: 10),
      Container(width: 42, height: 5, decoration: BoxDecoration(color: M.line, borderRadius: BorderRadius.circular(4))),
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: M.ink)),
        ),
      ),
    ]);

void snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String langLabel(String l) => switch (l) { 'ur' => 'اردو', 'hi' => 'हिन्दी', _ => 'English' };

/// Coloured meme cover: gradient, floating emoji, title (until real thumbnails come from the admin panel)
class MemeCover extends StatelessWidget {
  final Meme meme;
  final double emojiSize;
  final bool showTitle;
  const MemeCover({super.key, required this.meme, this.emojiSize = 46, this.showTitle = true});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [meme.c1, meme.c2]),
        ),
        child: Stack(fit: StackFit.expand, children: [
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .14)),
            ),
          ),
          Center(child: Floaty(amp: 5, child: Text(meme.emoji, style: TextStyle(fontSize: emojiSize)))),
          if (showTitle)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 18, 10, 9),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: .55)],
                  ),
                ),
                child: Text(meme.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5, height: 1.3)),
              ),
            ),
        ]),
      );
}

/// Grid tile: cover + likes + duration
class MemeTile extends StatelessWidget {
  final Meme meme;
  final VoidCallback onTap;
  const MemeTile({super.key, required this.meme, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final fav = s.favMemes.contains(meme.id);
    return Pressable(
      scale: .96,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(fit: StackFit.expand, children: [
          MemeCover(meme: meme),
          Positioned(
            top: 8,
            left: 8,
            child: _chip(Icons.favorite_rounded, Store.compact(s.likesOf(meme)), s.liked.contains(meme.id) ? M.heart : Colors.white),
          ),
          Positioned(top: 8, right: 8, child: _chip(Icons.play_arrow_rounded, '0:${meme.sec.toString().padLeft(2, '0')}', Colors.white)),
          if (fav)
            const Positioned(
              right: 8,
              bottom: 44,
              child: Icon(Icons.bookmark_rounded, color: M.yellow, size: 20),
            ),
        ]),
      ),
    );
  }

  Widget _chip(IconData i, String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(i, size: 13, color: c),
          const SizedBox(width: 3),
          Text(t, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600)),
        ]),
      );
}

/// One sticker (3D image, or emoji with an outlined caption)
class StickerView extends StatelessWidget {
  final Sticker sticker;
  final double size;
  const StickerView(this.sticker, {super.key, this.size = 90});
  @override
  Widget build(BuildContext context) {
    if (sticker.image != null) {
      return ClipRRect(borderRadius: BorderRadius.circular(size * .2), child: Image.asset(sticker.image!, width: size, height: size, fit: BoxFit.cover));
    }
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        Text(sticker.emoji, style: TextStyle(fontSize: size * .58)),
        if (sticker.caption.isNotEmpty)
          Positioned(
            bottom: 0,
            child: Stack(children: [
              Text(sticker.caption,
                  style: TextStyle(
                    fontSize: size * .15,
                    fontWeight: FontWeight.w800,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 4
                      ..color = Colors.white,
                  )),
              Text(sticker.caption, style: TextStyle(fontSize: size * .15, fontWeight: FontWeight.w800, color: M.navy)),
            ]),
          ),
      ]),
    );
  }
}
