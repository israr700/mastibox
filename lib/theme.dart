import 'package:flutter/material.dart';

/// Masti Box design system: sunny yellow + coral on warm cream (light) or deep navy (dark).
/// Brand colours are const; surface colours are getters (never inside a `const` expression).
class M {
  static bool dark = false;

  static const yellow = Color(0xFFFFC93C);
  static const coral = Color(0xFFFF6B4A);
  static const navy = Color(0xFF14213D);
  static const navyDeep = Color(0xFF0B1530);
  static const mint = Color(0xFF2EC4A6);
  static const whatsapp = Color(0xFF25D366);
  static const heart = Color(0xFFFF3B5C);

  static Color get bg => dark ? const Color(0xFF0B1530) : const Color(0xFFFDF5EC);
  static Color get card => dark ? const Color(0xFF16244A) : Colors.white;
  static Color get card2 => dark ? const Color(0xFF1C2D58) : const Color(0xFFF8EDDF);
  static Color get ink => dark ? const Color(0xFFF2F4FA) : const Color(0xFF14213D);
  static Color get sub => dark ? const Color(0xFFAAB4CF) : const Color(0xFF5C6680);
  static Color get muted => dark ? const Color(0xFF7782A3) : const Color(0xFF9AA0B3);
  static Color get line => dark ? const Color(0xFF24365F) : const Color(0xFFF0E4D3);
  static Color get yellowSoft => dark ? const Color(0xFF3A3420) : const Color(0xFFFFF1C9);
  static Color get coralSoft => dark ? const Color(0xFF44262A) : const Color(0xFFFFE3DC);

  static const sunGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD866), yellow, Color(0xFFFFA93C)],
  );
  static const coralGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A63), coral, Color(0xFFF2456B)],
  );
  static const navyGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF233766), navy, navyDeep],
  );

  static List<BoxShadow> shadow([double a = .08]) => [
        BoxShadow(color: navy.withValues(alpha: dark ? a * 3 : a), blurRadius: 22, offset: const Offset(0, 10)),
      ];

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: coral,
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: coral,
        secondary: yellow,
        surface: card,
      ),
    );
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: line));
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink, fontFamily: 'Poppins'),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: bg,
        elevation: 0,
        foregroundColor: ink,
        titleTextStyle: TextStyle(fontFamily: 'Poppins', color: ink, fontSize: 19, fontWeight: FontWeight.w700),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
        contentTextStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: bg, surfaceTintColor: bg),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: coral, width: 1.6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? coral : null),
      ),
    );
  }
}
