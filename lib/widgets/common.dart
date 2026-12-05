import 'dart:math' as math;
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
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.margin = EdgeInsets.zero, this.radius = 24, this.color});
  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? M.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: M.line),
          boxShadow: M.light ? M.shadow : null,
        ),
        child: child,
      );
}

/// Primary pill button (lime by default)
class BigButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Gradient gradient;
  final Color fg;
  final double height;
  const BigButton(this.label, {super.key, this.icon, this.onTap, this.gradient = M.limeGrad, this.fg = M.night, this.height = 58});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: M.glow(gradient.colors[1], .35, 22),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            if (icon != null) ...[const SizedBox(width: 8), Icon(icon, color: fg, size: 21)],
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
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 3)],
          Text(text, style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.w700)),
        ]),
      );
}

/// The mascot with a soft glow behind it, floating
class Mascot extends StatelessWidget {
  final String pose; // laugh, phone, heart, sleep, search, sad
  final double size;
  final Color glow;
  const Mascot(this.pose, {super.key, this.size = 200, this.glow = M.lime});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.2,
        height: size * 1.2,
        child: Stack(alignment: Alignment.center, children: [
          Container(
            width: size * .8,
            height: size * .8,
            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: glow.withValues(alpha: M.light ? .35 : .28), blurRadius: size * .45)]),
          ),
          Floaty(amp: size * .04, child: Image.asset('assets/images/mascot_$pose.webp', width: size, height: size)),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final String title, text, pose;
  final Widget? action;
  const EmptyState({super.key, required this.title, required this.text, this.pose = 'sleep', this.action});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(36, 20, 36, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Mascot(pose, size: 170),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: M.ink)),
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
        padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
        child: Row(children: [
          Expanded(
            child: Text('$text${emoji == null ? '' : ' $emoji'}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: M.ink, letterSpacing: -.3)),
          ),
          if (onMore != null)
            Pressable(
              onTap: onMore,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: M.card2, borderRadius: BorderRadius.circular(20)),
                child: Text(tr('See all'), style: TextStyle(color: M.limeText, fontWeight: FontWeight.w700, fontSize: 12.5)),
              ),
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
          child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: M.ink)),
        ),
      ),
    ]);

void snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String langLabel(String l) => switch (l) { 'ur' => 'اردو', 'hi' => 'हिन्दी', _ => 'English' };

/// Slowly drifting lime / orange glow blobs (screen backgrounds)
class GlowBackground extends StatefulWidget {
  final Widget child;
  const GlowBackground({super.key, required this.child});
  @override
  State<GlowBackground> createState() => _GlowBackgroundState();
}

class _GlowBackgroundState extends State<GlowBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = _c.value * 2 * math.pi;
              return Stack(children: [
                Positioned(left: -120 + 40 * math.sin(t), top: -60 + 50 * math.cos(t), child: _blob(320, M.lime)),
                Positioned(right: -140 + 40 * math.cos(t), top: 260 + 60 * math.sin(t * 1.3), child: _blob(300, M.orange)),
              ]);
            },
          ),
        ),
        widget.child,
      ]);

  Widget _blob(double s, Color c) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [c.withValues(alpha: M.light ? .22 : .16), c.withValues(alpha: 0)]),
        ),
      );
}

/// Meme cover: dark gradient tinted with the category colour, its 3D icon, title
/// (real thumbnails replace this in the Firebase step)
class MemeCover extends StatelessWidget {
  final Meme meme;
  final bool showTitle;
  final double iconScale;
  final bool showEmoji;
  const MemeCover({super.key, required this.meme, this.showTitle = true, this.iconScale = .62, this.showEmoji = true});
  @override
  Widget build(BuildContext context) {
    final cat = catOf(meme.cat);
    return LayoutBuilder(builder: (_, box) {
      final w = box.maxWidth.isFinite ? box.maxWidth : 200.0;
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(cat.color, M.night, .55)!, Color.lerp(cat.color, M.night, .88)!],
          ),
        ),
        child: Stack(fit: StackFit.expand, children: [
          Positioned(
            right: -w * .15,
            top: -w * .1,
            child: Container(
              width: w * .9,
              height: w * .9,
              decoration: BoxDecoration(shape: BoxShape.circle, color: cat.color.withValues(alpha: .18)),
            ),
          ),
          Align(
            alignment: const Alignment(.15, -.25),
            child: Transform.rotate(
              angle: -.12,
              child: Floaty(
                amp: 4,
                child: cat.image != null
                    ? Image.asset(cat.image!, width: w * iconScale)
                    : Text(cat.emoji, style: TextStyle(fontSize: w * .4)),
              ),
            ),
          ),
          if (showEmoji) Positioned(left: 10, top: 10, child: Text(meme.emoji, style: TextStyle(fontSize: math.max(16.0, w * .12)))),
          if (showTitle)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 26, 12, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: .8)],
                  ),
                ),
                child: Text(meme.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13, height: 1.3)),
              ),
            ),
        ]),
      );
    });
  }
}

/// Grid tile: cover + likes + duration
class MemeTile extends StatelessWidget {
  final Meme meme;
  final VoidCallback onTap;
  final double radius;
  const MemeTile({super.key, required this.meme, required this.onTap, this.radius = 22});
  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final liked = s.liked.contains(meme.id);
    return Pressable(
      scale: .96,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(fit: StackFit.expand, children: [
          MemeCover(meme: meme),
          Positioned(
            top: 8,
            right: 8,
            child: _chip(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, Store.compact(s.likesOf(meme)), liked ? M.heart : Colors.white),
          ),
          Positioned(
            right: 10,
            bottom: 52,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: M.lime, shape: BoxShape.circle, boxShadow: M.glow(M.lime, .5, 14)),
              child: const Icon(Icons.play_arrow_rounded, color: M.night, size: 22),
            ),
          ),
          if (s.favMemes.contains(meme.id))
            const Positioned(left: 8, bottom: 52, child: Icon(Icons.bookmark_rounded, color: M.lime, size: 20)),
        ]),
      ),
    );
  }

  Widget _chip(IconData i, String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(i, size: 13, color: c),
          const SizedBox(width: 3),
          Text(t, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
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
    if (sticker.image != null) return Image.asset(sticker.image!, width: size, height: size);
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
              Text(sticker.caption, style: TextStyle(fontSize: size * .15, fontWeight: FontWeight.w800, color: M.night)),
            ]),
          ),
      ]),
    );
  }
}

/// Square 3D category tile
class CatIcon extends StatelessWidget {
  final Category cat;
  final double size;
  const CatIcon(this.cat, {super.key, this.size = 72});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cat.color.withValues(alpha: M.light ? .28 : .22), cat.color.withValues(alpha: M.light ? .1 : .05)],
          ),
          border: Border.all(color: cat.color.withValues(alpha: .35)),
        ),
        padding: EdgeInsets.all(size * .1),
        child: cat.image != null ? Image.asset(cat.image!) : Center(child: Text(cat.emoji, style: TextStyle(fontSize: size * .45))),
      );
}
