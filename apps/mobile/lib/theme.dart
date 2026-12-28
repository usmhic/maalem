import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:material_ui/material_ui.dart';

/// Maalem's palette, shared with the web app (apps/web/src/app.css).
abstract final class Brand {
  static const blue900 = Color(0xFF16265C);
  static const blue700 = Color(0xFF233F94);
  static const blue600 = Color(0xFF3557BF);
  static const blue100 = Color(0xFFDDE5F8);
  static const blue50 = Color(0xFFF0F3FC);

  /// The yellow of a folding rule, the accent of the logo. Always with dark text on it.
  static const rule400 = Color(0xFFFFC533);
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

  /// The page, bars and cards at night.
  static const night950 = Color(0xFF020617);
  static const night900 = Color(0xFF0F172A);
  static const night800 = Color(0xFF1E293B);
  static const night700 = Color(0xFF334155);
  static const night600 = Color(0xFF475569);

  /// The blue behind the logo while the app starts, the same as in the phone's own start screen.
  static Color ground(Brightness brightness) => brightness == Brightness.dark ? blue900 : blue700;
}

/// A quiet background with a text colour that reads well on it.
typedef Tone = ({Color background, Color foreground});

/// Colours that mean something, by day and by night. Always shown with words.
class Tones extends ThemeExtension<Tones> {
  const Tones._({
    required this.info,
    required this.done,
    required this.waiting,
    required this.problem,
    required this.quiet,
    required this.star,
    required this.verified,
  });

  static const day = Tones._(
    info: (background: Brand.blue100, foreground: Brand.blue900),
    done: (background: Brand.green100, foreground: Brand.green700),
    waiting: (background: Brand.amber100, foreground: Brand.amber600),
    problem: (background: Brand.clay100, foreground: Brand.clay600),
    quiet: (background: Brand.gray200, foreground: Brand.ink500),
    star: Brand.amber600,
    verified: Brand.blue600,
  );

  static const night = Tones._(
    info: (background: Brand.blue900, foreground: Brand.blue100),
    done: (background: Color(0xFF123524), foreground: Color(0xFFB4E6C5)),
    waiting: (background: Color(0xFF3D2C08), foreground: Brand.rule400),
    problem: (background: Color(0xFF4A1712), foreground: _clayAtNight),
    quiet: (background: Brand.night700, foreground: Brand.gray200),
    star: Brand.rule400,
    verified: Color(0xFFA9BDF3),
  );

  final Tone info;
  final Tone done;
  final Tone waiting;
  final Tone problem;
  final Tone quiet;
  final Color star;
  final Color verified;

  @override
  Tones copyWith() => this;

  @override
  Tones lerp(Tones? other, double t) => other == null || t < 0.5 ? this : other;
}

/// The brand's red is too dark to read on a night background.
const _clayAtNight = Color(0xFFFFB4A9);

extension TonesOf on BuildContext {
  Tones get tones => Theme.of(this).extension<Tones>()!;
}

/// The bundled font (assets/fonts): IBM Plex Sans Arabic, which draws both the
/// Arabic and the Latin letters, so the two sit well in the same sentence.
const brandFont = 'IBMPlexSansArabic';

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
    // Quieter buttons, chosen chips and highlighted cards wear the brand's own light blue.
    secondaryContainer: dark ? Brand.blue900 : Brand.blue100,
    onSecondaryContainer: dark ? Brand.blue100 : Brand.blue900,
    primaryContainer: dark ? Brand.blue900 : Brand.blue100,
    onPrimaryContainer: dark ? Brand.blue100 : Brand.blue900,
    error: dark ? _clayAtNight : Brand.clay600,
    onError: dark ? const Color(0xFF4A1712) : Colors.white,
    surface: dark ? Brand.night900 : Brand.gray50,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness, fontFamily: brandFont);
  final textTheme = _tune(base.textTheme, arabic: arabic);
  const radius = BorderRadius.all(Radius.circular(14));
  return base.copyWith(
    extensions: [dark ? Tones.night : Tones.day],
    textTheme: textTheme,
    primaryTextTheme: _tune(base.primaryTextTheme, arabic: arabic),
    scaffoldBackgroundColor: dark ? Brand.night950 : Brand.gray100,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? Brand.night950 : Brand.gray100,
      foregroundColor: dark ? Brand.gray50 : Brand.ink900,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: dark ? Brand.night800 : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: dark ? Brand.night700 : Brand.gray200),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? Brand.night800 : Colors.white,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: dark ? Brand.night600 : Brand.gray300),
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
      side: BorderSide(color: dark ? Brand.night600 : Brand.gray300),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? Brand.night900 : Colors.white,
      indicatorColor: dark ? Brand.blue900 : Brand.blue100,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelMedium!.copyWith(
          fontSize: 12,
          letterSpacing: 0,
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: dark ? Brand.night900 : Colors.white,
      indicatorColor: dark ? Brand.blue900 : Brand.blue100,
      selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        fontSize: 12,
        color: scheme.primary,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(fontSize: 12, color: scheme.onSurfaceVariant),
    ),
    cupertinoOverrideTheme: CupertinoThemeData(primaryColor: scheme.primary, brightness: brightness),
  );
}
