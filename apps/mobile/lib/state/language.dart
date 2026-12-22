import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app language, kept between launches: French (the default), Arabic, English or Spanish.
class LanguageController extends ChangeNotifier {
  LanguageController({String? initial}) : _code = _supported(initial);

  static const supported = ['fr', 'ar', 'en', 'es'];

  /// Each language named in itself, for the language picker.
  static const names = {'fr': 'Français', 'ar': 'العربية', 'en': 'English', 'es': 'Español'};
  static const _key = 'maalem.language';

  String _code;

  String get code => _code;
  Locale get locale => Locale(_code);
  bool get isArabic => _code == 'ar';

  /// Saved choice, else the device language when supported, else French.
  static Future<LanguageController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return LanguageController(initial: saved ?? device);
  }

  Future<void> set(String code) async {
    final next = _supported(code);
    if (next == _code) return;
    _code = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, next);
  }

  static String _supported(String? code) => supported.contains(code) ? code! : 'fr';
}
