import 'package:flutter/material.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'shell.dart';

class _Page {
  final String pose, title, body, chip;
  const _Page(this.pose, this.title, this.body, this.chip);
}

const _pages = [
  _Page('laugh', 'Thousands of funny memes', 'Video memes and stickers in Urdu, Hindi and English, fresh every day.', '😂 Memes'),
  _Page('phone', 'Send straight to WhatsApp', 'One tap to send any meme to a chat or put it on your status.', '🚀 WhatsApp'),
  _Page('heart', 'Like, save and see what\'s hot', 'Your favourites in one place, and the most liked memes on top.', '❤️ Trending'),
];

/// Dark onboarding: big floating mascot, segmented progress, bold headline
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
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

  void _done() => Navigator.of(context).pushReplacement(smooth(const LangPickScreen(first: true)));

  void _next() {
    if (_page.round() >= _pages.length - 1) {
      _done();
    } else {
      _pc.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page > _pages.length - 1.5;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: GlowBackground(
        child: Stack(children: [
          PageView.builder(
            controller: _pc,
            itemCount: _pages.length,
            itemBuilder: (_, i) {
              final d = _page - i;
              final p = _pages[i];
              final o = (1 - d.abs()).clamp(0.0, 1.0);
              return Padding(
                padding: EdgeInsets.fromLTRB(26, top + 80, 26, 150),
                child: Column(children: [
                  Expanded(
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(d * 220, d.abs() * 40),
                        child: Transform.rotate(
                          angle: d * .35,
                          child: Opacity(opacity: o, child: Mascot(p.pose, size: 250)),
                        ),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: (1 - d.abs() * 1.6).clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(d * -80, 0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tag(p.chip, fg: M.night, bg: M.lime),
                        const SizedBox(height: 14),
                        Text(tr(p.title), style: TextStyle(fontSize: 34, height: 1.1, fontWeight: FontWeight.w800, color: M.ink, letterSpacing: -1)),
                        const SizedBox(height: 12),
                        Text(tr(p.body), style: TextStyle(fontSize: 15, height: 1.55, color: M.sub)),
                      ]),
                    ),
                  ),
                ]),
              );
            },
          ),
          Positioned(
            top: top + 16,
            left: 22,
            right: 14,
            child: Row(children: [
              for (var i = 0; i < _pages.length; i++)
                Expanded(
                  child: Container(
                    height: 5,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(color: M.line, borderRadius: BorderRadius.circular(4)),
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: (_page - i + 1).clamp(0.0, 1.0),
                      child: Container(decoration: BoxDecoration(color: M.lime, borderRadius: BorderRadius.circular(4))),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              AnimatedOpacity(
                opacity: last ? 0 : 1,
                duration: const Duration(milliseconds: 250),
                child: TextButton(onPressed: last ? null : _done, child: Text(tr('Skip'), style: TextStyle(color: M.sub, fontWeight: FontWeight.w600))),
              ),
            ]),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 34 + MediaQuery.of(context).padding.bottom,
            child: BigButton(last ? tr('Let\'s go!') : tr('Next'), icon: Icons.arrow_forward_rounded, onTap: _next, height: 60),
          ),
        ]),
      ),
    );
  }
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
        body: GlowBackground(
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 18, 22, 30), children: [
              if (widget.first) ...[
                FadeSlide(child: Center(child: Mascot('search', size: 150))),
                FadeSlide(
                  delay: 60,
                  child: Text(tr('Choose your languages'), style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: M.ink, letterSpacing: -.8)),
                ),
                const SizedBox(height: 6),
                FadeSlide(delay: 90, child: Text(tr('You can change this any time in Settings.'), style: TextStyle(color: M.sub))),
                const SizedBox(height: 24),
              ],
              FadeSlide(delay: 120, child: _title(tr('App language'))),
              FadeSlide(
                delay: 150,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: M.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: M.line)),
                  child: Row(children: [
                    for (final (code, native, _, _) in _langs)
                      Expanded(
                        child: Pressable(
                          onTap: () {
                            Store.I.uiLang = code;
                            Store.I.save();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: Store.I.uiLang == code ? M.lime : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                            child: Text(native,
                                style: TextStyle(color: Store.I.uiLang == code ? M.night : M.ink, fontWeight: FontWeight.w700, fontSize: 15)),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 26),
              FadeSlide(delay: 180, child: _title(tr('Show memes in'))),
              for (var i = 0; i < _langs.length; i++)
                FadeSlide(
                  delay: 210 + i * 60,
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
                            color: M.card,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: on ? M.lime : M.line, width: on ? 2 : 1),
                            boxShadow: on ? M.glow(M.lime, .15, 18) : null,
                          ),
                          child: Row(children: [
                            Text(flag, style: const TextStyle(fontSize: 30)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(native, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: M.ink)),
                                Text('$en ${tr('memes')}', style: TextStyle(color: M.sub, fontSize: 12.5)),
                              ]),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: on ? M.lime : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(color: on ? M.lime : M.muted, width: 2),
                              ),
                              child: on ? const Icon(Icons.check_rounded, color: M.night, size: 18) : null,
                            ),
                          ]),
                        ),
                      ),
                    );
                  }),
                ),
              const SizedBox(height: 22),
              FadeSlide(delay: 420, child: BigButton(widget.first ? tr('Start laughing') : tr('Save'), icon: Icons.arrow_forward_rounded, onTap: _done)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
        child: Text(t.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w700, color: M.sub, fontSize: 12, letterSpacing: 1.4)),
      );
}
