import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import 'onboarding.dart';
import 'shell.dart';

/// Splash: the box drops in and bounces, emojis burst out, the name pops letter by letter
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  static const _burst = ['😂', '🤣', '😎', '❤️', '🔥', '🎉', '😜', '👍'];

  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future.wait([Store.I.load(), Future.delayed(const Duration(milliseconds: 3000))]);
    if (!mounted) return;
    Store.I.refresh();
    Navigator.of(context).pushReplacement(smooth(Store.I.onboarded ? const Shell() : const OnboardingScreen()));
  }

  @override
  void dispose() {
    _c.dispose();
    _loop.dispose();
    super.dispose();
  }

  double _seg(double a, double b) => ((_c.value - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: M.navyDeep,
        body: AnimatedBuilder(
          animation: Listenable.merge([_c, _loop]),
          builder: (_, __) {
            final drop = Curves.bounceOut.transform(_seg(0, .4));
            final burst = Curves.easeOutCubic.transform(_seg(.35, .8));
            final name = _seg(.45, .8);
            final tag = Curves.easeOut.transform(_seg(.7, .95));
            const word = 'Masti Box';
            final shown = (word.length * name).ceil();
            final size = MediaQuery.of(context).size;
            return Stack(fit: StackFit.expand, children: [
              Opacity(
                opacity: Curves.easeOut.transform(_seg(0, .5)),
                child: Image.asset('assets/images/header_bg.webp', fit: BoxFit.cover),
              ),
              Container(color: M.navyDeep.withValues(alpha: .35)),
              // emoji burst
              for (var i = 0; i < _burst.length; i++)
                Builder(builder: (_) {
                  final a = i / _burst.length * 2 * math.pi - math.pi / 2;
                  final r = 150 * burst + 6 * math.sin(_loop.value * 2 * math.pi + i);
                  return Positioned(
                    left: size.width / 2 - 20 + math.cos(a) * r,
                    top: size.height / 2 - 120 + math.sin(a) * r,
                    child: Opacity(
                      opacity: burst,
                      child: Transform.rotate(
                        angle: math.sin(_loop.value * 2 * math.pi + i) * .3,
                        child: Text(_burst[i], style: const TextStyle(fontSize: 34)),
                      ),
                    ),
                  );
                }),
              Positioned(
                left: 0,
                right: 0,
                top: size.height / 2 - 200 + (1 - drop) * -size.height * .6,
                child: Center(
                  child: Transform.rotate(
                    angle: math.sin(_loop.value * 2 * math.pi) * .04,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(44),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 40, offset: const Offset(0, 20))],
                      ),
                      child: Image.asset('assets/images/logo.webp'),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: size.height / 2 + 10,
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < word.length; i++)
                      AnimatedScale(
                        scale: i < shown ? 1 : 0,
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.elasticOut,
                        child: Text(word[i],
                            style: TextStyle(
                              color: i < 5 ? Colors.white : M.yellow,
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .5,
                            )),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: tag,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - tag)),
                      child: Text(tr('Laugh. Share. Repeat.'),
                          style: const TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 1.2, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ]),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 34 + MediaQuery.of(context).padding.bottom,
                child: Opacity(
                  opacity: tag,
                  child: const Text('Developed by Israr', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
