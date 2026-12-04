import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'shell.dart';

class _Page {
  final String image, title, body;
  const _Page(this.image, this.title, this.body);
}

const _pages = [
  _Page('assets/images/onboard_1.webp', 'Thousands of funny memes', 'Video memes and stickers in Urdu, Hindi and English, fresh every day.'),
  _Page('assets/images/onboard_2.webp', 'Send straight to WhatsApp', 'One tap to send any meme to a chat or put it on your status.'),
  _Page('assets/images/onboard_3.webp', 'Like, save and see what\'s hot', 'Your favourites in one place, and the most liked memes on top.'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final _pc = PageController();
  double _page = 0;
  late final AnimationController _blob = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    _blob.dispose();
    super.dispose();
  }

  void _next() {
    if (_page.round() >= _pages.length - 1) {
      Navigator.of(context).pushReplacement(smooth(const LangPickScreen(first: true)));
    } else {
      _pc.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page > _pages.length - 1.5;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5EC),
      body: Stack(children: [
        AnimatedBuilder(
          animation: _blob,
          builder: (_, __) {
            final t = _blob.value * 2 * math.pi;
            return Stack(children: [
              Positioned(left: -90 + 30 * math.sin(t), top: 70 + 40 * math.cos(t), child: _blobW(270, M.yellow.withValues(alpha: .35))),
              Positioned(right: -90 + 25 * math.cos(t), top: 320 + 30 * math.sin(t * 1.3), child: _blobW(230, M.coral.withValues(alpha: .22))),
            ]);
          },
        ),
        PageView.builder(
          controller: _pc,
          itemCount: _pages.length,
          itemBuilder: (_, i) {
            final d = _page - i;
            final p = _pages[i];
            return Padding(
              padding: EdgeInsets.fromLTRB(28, top + 70, 28, 170),
              child: Column(children: [
                Expanded(
                  child: Transform.translate(
                    offset: Offset(d * 170, 0),
                    child: Transform.rotate(
                      angle: d * .25,
                      child: Opacity(
                        opacity: (1 - d.abs()).clamp(0.0, 1.0),
                        child: Floaty(child: Image.asset(p.image, fit: BoxFit.contain)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Opacity(
                  opacity: (1 - d.abs() * 1.6).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(d * -60, 0),
                    child: Column(children: [
                      Text(tr(p.title),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 26, height: 1.25, fontWeight: FontWeight.w800, color: M.navy)),
                      const SizedBox(height: 10),
                      Text(tr(p.body), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, height: 1.55, color: Color(0xFF5C6680))),
                    ]),
                  ),
                ),
              ]),
            );
          },
        ),
        Positioned(
          top: top + 12,
          left: 20,
          right: 12,
          child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/images/logo.webp', width: 36, height: 36)),
            const SizedBox(width: 8),
            const Text('Masti Box', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: M.navy)),
            const Spacer(),
            if (!last)
              TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(smooth(const LangPickScreen(first: true))),
                child: Text(tr('Skip'), style: const TextStyle(color: Color(0xFF5C6680))),
              ),
          ]),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 34 + MediaQuery.of(context).padding.bottom,
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _pages.length; i++)
                Builder(builder: (_) {
                  final a = (1 - (_page - i).abs()).clamp(0.0, 1.0);
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8 + 22 * a,
                    height: 8,
                    decoration: BoxDecoration(color: Color.lerp(const Color(0xFFF0E4D3), M.coral, a), borderRadius: BorderRadius.circular(8)),
                  );
                }),
            ]),
            const SizedBox(height: 24),
            BigButton(last ? tr('Let\'s go!') : tr('Next'),
                icon: Icons.arrow_forward_rounded, gradient: last ? M.sunGrad : M.coralGrad, fg: last ? M.navy : Colors.white, height: 60, onTap: _next),
          ]),
        ),
      ]),
    );
  }

  Widget _blobW(double s, Color c) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [c, c.withValues(alpha: 0)])),
      );
}

/// Choose the app language and which meme languages to show
class LangPickScreen extends StatefulWidget {
  final bool first;
  const LangPickScreen({super.key, this.first = false});
  @override
  State<LangPickScreen> createState() => _LangPickScreenState();
}

class _LangPickScreenState extends State<LangPickScreen> {
  late final Set<String> _memes = {...Store.I.memeLangs};

  static const _langs = [
    ('ur', 'اردو', 'Urdu', '🇵🇰'),
    ('hi', 'हिन्दी', 'Hindi', '🇮🇳'),
    ('en', 'English', 'English', '🌍'),
  ];

  Future<void> _done() async {
    final s = Store.I;
    s.memeLangs = {..._memes};
    s.onboarded = true;
    await s.save();
    if (!mounted) return;
    if (widget.first) {
      Navigator.of(context).pushAndRemoveUntil(smooth(const Shell()), (_) => false);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.I,
      builder: (_, __) => Scaffold(
        appBar: widget.first ? null : AppBar(title: Text(tr('Languages'))),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(22, 18, 22, 30), children: [
            if (widget.first) ...[
              FadeSlide(child: Text(tr('Choose your languages'), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: M.ink))),
              const SizedBox(height: 6),
              FadeSlide(delay: 60, child: Text(tr('You can change this any time in Settings.'), style: TextStyle(color: M.sub))),
              const SizedBox(height: 24),
            ],
            FadeSlide(delay: 100, child: _title(tr('App language'))),
            FadeSlide(
              delay: 130,
              child: Row(children: [
                for (final (code, native, _, _) in _langs)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Pressable(
                        onTap: () {
                          Store.I.uiLang = code;
                          Store.I.save();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: Store.I.uiLang == code ? M.coralGrad : null,
                            color: Store.I.uiLang == code ? null : M.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Store.I.uiLang == code ? Colors.transparent : M.line),
                          ),
                          child: Text(native,
                              style: TextStyle(color: Store.I.uiLang == code ? Colors.white : M.ink, fontWeight: FontWeight.w700, fontSize: 15)),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 26),
            FadeSlide(delay: 170, child: _title(tr('Show memes in'))),
            for (var i = 0; i < _langs.length; i++)
              FadeSlide(
                delay: 200 + i * 60,
                child: Builder(builder: (_) {
                  final (code, native, en, flag) = _langs[i];
                  final on = _memes.contains(code);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Pressable(
                      onTap: () => setState(() {
                        if (on && _memes.length > 1) {
                          _memes.remove(code);
                        } else {
                          _memes.add(code);
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: on ? M.yellowSoft : M.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: on ? M.yellow : M.line, width: on ? 2 : 1),
                        ),
                        child: Row(children: [
                          Text(flag, style: const TextStyle(fontSize: 30)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(native, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: M.ink)),
                              Text('$en ${tr('memes')}', style: TextStyle(color: M.sub, fontSize: 12.5)),
                            ]),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                            child: Icon(on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                key: ValueKey(on), color: on ? M.coral : M.muted, size: 28),
                          ),
                        ]),
                      ),
                    ),
                  );
                }),
              ),
            const SizedBox(height: 22),
            FadeSlide(
              delay: 400,
              child: BigButton(widget.first ? tr('Start laughing') : tr('Save'), icon: Icons.emoji_emotions_rounded, onTap: _done),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
        child: Text(t, style: TextStyle(fontWeight: FontWeight.w700, color: M.ink, fontSize: 15)),
      );
}
