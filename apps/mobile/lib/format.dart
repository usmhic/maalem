import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show IconData, Icons;
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'config.dart';

/// Formatting shared by every screen. Amounts are integer centimes of MAD, and
/// dates are always shown in Moroccan time (Africa/Casablanca).
abstract final class Fmt {
  static tz.Location? _zone;

  static tz.Location get zone {
    if (_zone == null) {
      tzdata.initializeTimeZones();
      _zone = tz.getLocation(AppConfig.timeZone);
    }
    return _zone!;
  }

  static const _locales = {'fr': 'fr_MA', 'ar': 'ar_MA', 'en': 'en_GB', 'es': 'es_ES'};

  /// Every locale whose date names the app loads at start.
  static Iterable<String> get locales => _locales.values;

  static String _locale(String lang) => _locales[lang] ?? 'fr_MA';

  /// An instant converted to Moroccan wall-clock time.
  static tz.TZDateTime local(DateTime value) => tz.TZDateTime.from(value, zone);

  static String mad(int? centimes, String lang) {
    if (centimes == null) return '—';
    final whole = centimes % 100 == 0;
    final format = NumberFormat.currency(
      locale: _locale(lang),
      symbol: lang == 'ar' ? 'د.م.' : 'MAD',
      decimalDigits: whole ? 0 : 2,
    );
    return format.format(centimes / 100);
  }

  static String dateTime(DateTime? value, String lang) {
    if (value == null) return '—';
    return DateFormat('EEE d MMM, HH:mm', _locale(lang)).format(local(value));
  }

  static String date(DateTime? value, String lang) {
    if (value == null) return '—';
    return DateFormat.yMMMd(_locale(lang)).format(local(value));
  }

  static String time(DateTime value, String lang) => DateFormat.Hm(_locale(lang)).format(local(value));

  /// "Mon 21 Dec" for a "YYYY-MM-DD" day.
  static String day(String isoDate, String lang) =>
      DateFormat('EEE d MMM', _locale(lang)).format(DateTime.parse(isoDate));

  /// "250,50" or "250.5" typed by a user -> 25050 centimes; null if invalid.
  static int? parseMad(String text) {
    final cleaned = text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value < 0) return null;
    return (value * 100).round();
  }

  /// Centimes -> text for an input field ("250" or "250.50").
  static String madInput(int? centimes) {
    if (centimes == null) return '';
    return centimes % 100 == 0 ? '${centimes ~/ 100}' : (centimes / 100).toStringAsFixed(2);
  }

  /// A Moroccan wall-clock date and time -> ISO 8601 with its offset, e.g. `2026-12-18T10:30:00+01:00`.
  static String isoInMorocco(DateTime wallClock) {
    final t = tz.TZDateTime(zone, wallClock.year, wallClock.month, wallClock.day, wallClock.hour, wallClock.minute);
    String two(int n) => n.toString().padLeft(2, '0');
    final offset = t.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final minutes = offset.inMinutes.abs();
    return '${t.year}-${two(t.month)}-${two(t.day)}T${two(t.hour)}:${two(t.minute)}:00'
        '$sign${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }
}

/// Icon shown for each service category (the same list as the web app).
const categoryIcons = <String, IconData>{
  'plumbing': Icons.plumbing,
  'electrical': Icons.electrical_services,
  'ac': Icons.ac_unit,
  'appliance': Icons.local_laundry_service_outlined,
  'painting': Icons.format_paint_outlined,
  'carpentry': Icons.carpenter,
  'masonry': Icons.foundation,
  'aluminium': Icons.window_outlined,
  'locksmith': Icons.key_outlined,
  'waterproofing': Icons.water_drop_outlined,
  'cleaning': Icons.cleaning_services_outlined,
  'gardening': Icons.yard_outlined,
  'handyman': Icons.handyman_outlined,
  'moving': Icons.local_shipping_outlined,
};

IconData categoryIcon(String key) => categoryIcons[key] ?? Icons.handyman_outlined;
