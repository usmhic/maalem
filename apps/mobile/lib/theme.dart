import 'package:material_ui/material_ui.dart';

/// Maalem's palette, shared with the web app (apps/web/src/app.css).
abstract final class Brand {
  static const teal900 = Color(0xFF0A3D35);
  static const teal700 = Color(0xFF0F6B5C);
  static const teal600 = Color(0xFF12806D);
  static const teal100 = Color(0xFFDCEFEA);
  static const teal50 = Color(0xFFEEF7F4);
  static const sand50 = Color(0xFFFBFAF7);
  static const sand100 = Color(0xFFF6F4EF);
  static const sand200 = Color(0xFFEBE6DC);
  static const sand300 = Color(0xFFDDD6C7);
  static const ink900 = Color(0xFF1C1B19);
  static const ink700 = Color(0xFF3D3A35);
  static const ink500 = Color(0xFF6B665D);
  static const clay600 = Color(0xFFB4472F);
  static const clay100 = Color(0xFFFBE9E4);
  static const amber600 = Color(0xFFA86A00);
  static const amber100 = Color(0xFFFFF3D6);
  static const green700 = Color(0xFF1F7A3D);
  static const green100 = Color(0xFFE1F4E7);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.teal700,
    brightness: brightness,
    primary: dark ? Brand.teal100 : Brand.teal700,
    onPrimary: dark ? Brand.teal900 : Colors.white,
    secondary: Brand.amber600,
    error: Brand.clay600,
    surface: dark ? const Color(0xFF151513) : Brand.sand50,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
  // Arabic and emoji fonts to try before the platform's own fallback (they match
  // the web app's stack; platforms without them skip the names).
  const fallback = ['Noto Naskh Arabic', 'Noto Sans Arabic', 'Noto Color Emoji'];
  final textTheme = base.textTheme.apply(fontFamilyFallback: fallback);
  const radius = BorderRadius.all(Radius.circular(14));
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: base.primaryTextTheme.apply(fontFamilyFallback: fallback),
    scaffoldBackgroundColor: dark ? const Color(0xFF0F0F0E) : Brand.sand100,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF0F0F0E) : Brand.sand100,
      foregroundColor: dark ? Brand.sand50 : Brand.ink900,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: dark ? const Color(0xFF1C1B19) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: dark ? const Color(0xFF2C2A27) : Brand.sand200),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1C1B19) : Colors.white,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: dark ? const Color(0xFF3D3A35) : Brand.sand300),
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
      side: BorderSide(color: dark ? const Color(0xFF3D3A35) : Brand.sand300),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF151513) : Colors.white,
      indicatorColor: dark ? Brand.teal900 : Brand.teal100,
    ),
  );
}
