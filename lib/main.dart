import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/store.dart';
import 'i18n.dart';
import 'screens/splash.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MemzyApp());
}

class MemzyApp extends StatelessWidget {
  const MemzyApp({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Store.I,
        builder: (_, __) => MaterialApp(
          title: 'Memzy',
          debugShowCheckedModeBanner: false,
          theme: M.theme(),
          builder: (context, child) => Directionality(
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: (M.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
                  .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: M.bg),
              child: child ?? const SizedBox(),
            ),
          ),
          home: const SplashScreen(),
        ),
      );
}
