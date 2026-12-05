import 'package:flutter/material.dart';

/// Masti Box "Neon Pop" design system.
/// Dark charcoal + electric lime + tangerine (dark is the default), with a clean light mode.
/// Brand colours are const; surface colours are getters (never inside a `const` expression).
class M {
  static bool light = false;

  // brand
  static const lime = Color(0xFFC8F560);
  static const limeDeep = Color(0xFF9BD12E);
  static const orange = Color(0xFFFF7A1A);
  static const heart = Color(0xFFFF3D6E);
  static const whatsapp = Color(0xFF25D366);
  static const night = Color(0xFF0D0E12); // text on lime, dark background
  static const sky = Color(0xFF4FC3F7);

  // surfaces
  static Color get bg => light ? const Color(0xFFF4F5EF) : const Color(0xFF0D0E12);
  static Color get card => light ? Colors.white : const Color(0xFF17181F);
  static Color get card2 => light ? const Color(0xFFEAECE3) : const Color(0xFF20222B);
  static Color get line => light ? const Color(0xFFE1E4D8) : const Color(0xFF2A2D38);
  static Color get ink => light ? const Color(0xFF0D0E12) : Colors.white;
  static Color get sub => light ? const Color(0xFF5B6070) : const Color(0xFFA1A5B4);
  static Color get muted => light ? const Color(0xFF9096A6) : const Color(0xFF6B7080);
  static Color get limeText => light ? const Color(0xFF5E8C00) : lime; // lime that stays readable on light bg

  static const limeGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDCFF8A), lime, limeDeep],
  );
  static const orangeGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFA15C), orange, Color(0xFFF2501F)],
  );
  static const heartGrad = LinearGradient(colors: [Color(0xFFFF7A9A), heart]);

  static List<BoxShadow> glow(Color c, [double a = .45, double blur = 24]) => [
        BoxShadow(color: c.withValues(alpha: a), blurRadius: blur, offset: const Offset(0, 6)),
      ];

  static List<BoxShadow> get shadow => light
      ? [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 20, offset: const Offset(0, 8))]
      : [BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 20, offset: const Offset(0, 10))];

  static ThemeData theme() {
    final b = light ? Brightness.light : Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      brightness: b,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: lime, brightness: b, primary: light ? limeDeep : lime, secondary: orange, surface: card),
    );
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: line));
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink, fontFamily: 'Poppins'),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: bg,
        elevation: 0,
        foregroundColor: ink,
        titleTextStyle: TextStyle(fontFamily: 'Poppins', color: ink, fontSize: 20, fontWeight: FontWeight.w800),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: light ? night : card2,
        contentTextStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: card, surfaceTintColor: card),
      dialogTheme: DialogThemeData(backgroundColor: card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: lime, width: 1.6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? night : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? lime : null),
      ),
    );
  }
}
