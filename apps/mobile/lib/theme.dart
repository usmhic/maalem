import 'package:material_ui/material_ui.dart';

/// Maalem's palette, shared with the web app (apps/web/src/app.css).
abstract final class Brand {
  static const blue900 = Color(0xFF0C2D6B);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue600 = Color(0xFF2563EB);
  static const blue100 = Color(0xFFDBE6FE);
  static const blue50 = Color(0xFFEEF4FF);
  static const gray50 = Color(0xFFF8FAFC);
  static const gray100 = Color(0xFFF1F5F9);
  static const gray200 = Color(0xFFE2E8F0);
  static const gray300 = Color(0xFFCBD5E1);
  static const ink900 = Color(0xFF0F172A);
  static const ink700 = Color(0xFF334155);
  static const ink500 = Color(0xFF526176);
  static const clay600 = Color(0xFFB42318);
  static const clay100 = Color(0xFFFDECEA);
  static const amber600 = Color(0xFF9A5B00);
  static const amber100 = Color(0xFFFFF4D6);
  static const green700 = Color(0xFF166534);
  static const green100 = Color(0xFFE3F6E9);
}

/// The bundled fonts (assets/fonts): Inter for Latin text, IBM Plex Sans Arabic
/// for Arabic. Arabic text uses Plex first, so its letters and digits match.
const latinFont = 'Inter';
const arabicFont = 'IBMPlexSansArabic';

/// Line heights: Arabic needs more room above and below than Latin text.
TextTheme _tune(TextTheme theme, {required bool arabic}) {
  TextStyle? heading(TextStyle? style, double tracking) =>
      style?.copyWith(fontWeight: FontWeight.w700, letterSpacing: arabic ? 0 : tracking, height: arabic ? 1.45 : 1.2);
  TextStyle? body(TextStyle? style) => style?.copyWith(height: arabic ? 1.7 : 1.5);
  return theme.copyWith(
    displaySmall: heading(theme.displaySmall, -0.8),
    headlineLarge: heading(theme.headlineLarge, -0.6),
    headlineMedium: heading(theme.headlineMedium, -0.5),
    headlineSmall: heading(theme.headlineSmall, -0.4),
    titleLarge: heading(theme.titleLarge, -0.3),
    titleMedium: theme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: theme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: body(theme.bodyLarge),
    bodyMedium: body(theme.bodyMedium),
    bodySmall: body(theme.bodySmall),
    labelLarge: theme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
  );
}

ThemeData buildTheme(Brightness brightness, {bool arabic = false}) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.blue700,
    brightness: brightness,
    primary: dark ? Brand.blue100 : Brand.blue700,
    onPrimary: dark ? Brand.blue900 : Colors.white,
    secondary: Brand.amber600,
    error: Brand.clay600,
    surface: dark ? const Color(0xFF0F172A) : Brand.gray50,
  );
  final family = arabic ? arabicFont : latinFont;
  // The other bundled font covers what the first lacks (Latin names inside
  // Arabic text and the other way round), then the platform's emoji font.
  final fallback = [arabic ? latinFont : arabicFont, 'Noto Color Emoji'];
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: family,
    fontFamilyFallback: fallback,
  );
  final textTheme = _tune(base.textTheme, arabic: arabic);
  const radius = BorderRadius.all(Radius.circular(14));
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: _tune(base.primaryTextTheme, arabic: arabic),
    scaffoldBackgroundColor: dark ? const Color(0xFF020617) : Brand.gray100,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF020617) : Brand.gray100,
      foregroundColor: dark ? Brand.gray50 : Brand.ink900,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: dark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: dark ? const Color(0xFF334155) : Brand.gray200),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1E293B) : Colors.white,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: dark ? const Color(0xFF475569) : Brand.gray300),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: BorderSide(color: dark ? const Color(0xFF475569) : Brand.gray300),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF0F172A) : Colors.white,
      indicatorColor: dark ? Brand.blue900 : Brand.blue100,
    ),
  );
}
