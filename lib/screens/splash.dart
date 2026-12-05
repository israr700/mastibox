import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/store.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import 'onboarding.dart';
import 'shell.dart';

/// Splash: Masti squashes in with a bounce, lime rings pulse, the name slides up
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();
  late final AnimationController _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();

  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future.wait([Store.I.load(), Future.delayed(const Duration(milliseconds: 2900))]);
    if (!mounted) return;
    Store.I.refresh();
    Navigator.of(context).pushReplacement(smooth(Store.I.onboarded ? const Shell() : const OnboardingScreen()));
  }

  @override
  void dispose() {
    _c.dispose();
    _ring.dispose();
    super.dispose();
  }

  double _seg(double a, double b) => ((_c.value - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: M.night),
      child: Scaffold(
        backgroundColor: M.night,
        body: AnimatedBuilder(
          animation: Listenable.merge([_c, _ring]),
          builder: (_, __) {
            final drop = _seg(0, .45);
            // squash & stretch landing
            final y = Curves.bounceOut.transform(drop);
            final squash = drop > .55 && drop < .9 ? math.sin((drop - .55) / .35 * math.pi) * .12 : 0.0;
            final name = Curves.easeOutCubic.transform(_seg(.45, .75));
            final tag = Curves.easeOut.transform(_seg(.7, .95));
            final size = MediaQuery.of(context).size;
            return Stack(fit: StackFit.expand, children: [
              // glow
              Center(
                child: Transform.translate(
                  offset: const Offset(0, -70),
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: M.lime.withValues(alpha: .35 * drop), blurRadius: 140)]),
                  ),
                ),
              ),
              // pulse rings
              for (var i = 0; i < 3; i++)
                Center(
                  child: Transform.translate(
                    offset: const Offset(0, -70),
                    child: Builder(builder: (_) {
                      final t = (_ring.value + i / 3) % 1.0;
                      return Opacity(
                        opacity: (1 - t) * .5 * name,
                        child: Container(
                          width: 200 + 180 * t,
                          height: 200 + 180 * t,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: M.lime, width: 2 * (1 - t) + .5)),
                        ),
                      );
                    }),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                top: size.height / 2 - 230 - (1 - y) * size.height * .5,
                child: Center(
                  child: Transform.scale(
                    scaleX: 1 + squash,
                    scaleY: 1 - squash,
                    alignment: Alignment.bottomCenter,
                    child: Image.asset('assets/images/mascot_laugh.webp', width: 220, height: 220),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: size.height / 2 + 20,
                child: Opacity(
                  opacity: name,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - name)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Masti', style: TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: -1)),
                      const SizedBox(width: 8),
                      Transform.rotate(
                        angle: -.06,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          decoration: BoxDecoration(color: M.lime, borderRadius: BorderRadius.circular(16), boxShadow: M.glow(M.lime, .5, 20)),
                          child: const Text('Box', style: TextStyle(color: M.night, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1)),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: size.height / 2 + 96,
                child: Opacity(
                  opacity: tag,
                  child: Text(tr('Laugh. Share. Repeat.'),
                      textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFA1A5B4), fontSize: 14.5, letterSpacing: 2, fontWeight: FontWeight.w500)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 34 + MediaQuery.of(context).padding.bottom,
                child: Opacity(
                  opacity: tag,
                  child: const Text('Developed by Israr', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
