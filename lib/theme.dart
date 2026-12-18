import 'package:flutter/material.dart';

/// Tokens from the NSMP prototype. Gold = "you are here / act here". Orange-red = problems only.
class Pal {
  final Color bg, card, ink, sub, line, navy, gold, exc, excBg, ok, okBg, warn, warnBg, off, offBg, violet, violetBg, band;
  const Pal({
    required this.bg, required this.card, required this.ink, required this.sub, required this.line, required this.navy,
    required this.gold, required this.exc, required this.excBg, required this.ok, required this.okBg, required this.warn,
    required this.warnBg, required this.off, required this.offBg, required this.violet, required this.violetBg, required this.band,
  });

  static const light = Pal(
    bg: Color(0xFFF4F6FA), card: Color(0xFFFFFFFF), ink: Color(0xFF0F1B33), sub: Color(0xFF4A5568), line: Color(0xFFDDE3EE),
    navy: Color(0xFF0B2A5B), gold: Color(0xFFF2B705), exc: Color(0xFFB93A08), excBg: Color(0xFFFCEBE3), ok: Color(0xFF0F6B32),
    okBg: Color(0xFFE3F4EA), warn: Color(0xFF875200), warnBg: Color(0xFFFFF1D6), off: Color(0xFF3F4856), offBg: Color(0xFFE8EBF0),
    violet: Color(0xFF5B21B6), violetBg: Color(0xFFEEE6FB), band: Color(0xFFDDF1E4),
  );
  static const dark = Pal(
    bg: Color(0xFF0A1220), card: Color(0xFF121C30), ink: Color(0xFFEAF0FA), sub: Color(0xFF9DABC4), line: Color(0xFF25324D),
    navy: Color(0xFF8EB4F5), gold: Color(0xFFF2B705), exc: Color(0xFFFF8A5C), excBg: Color(0xFF3A1C10), ok: Color(0xFF5FD58A),
    okBg: Color(0xFF0F2A1A), warn: Color(0xFFF4B94C), warnBg: Color(0xFF33260B), off: Color(0xFFAEB8C8), offBg: Color(0xFF1D2738),
    violet: Color(0xFFB79CF5), violetBg: Color(0xFF251A44), band: Color(0xFF12301F),
  );

  static Pal of(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: p.navy, brightness: b).copyWith(primary: p.navy, surface: p.card),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.card, indicatorColor: p.gold.withValues(alpha: 0.35), height: 68,
      labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: p.card, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line, width: 1.5)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line, width: 1.5)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.navy, width: 2)),
    ),
  );
}
