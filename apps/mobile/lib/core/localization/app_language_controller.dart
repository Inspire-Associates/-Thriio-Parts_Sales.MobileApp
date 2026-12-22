import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageController extends ChangeNotifier {
  AppLanguageController._();

  static final AppLanguageController instance = AppLanguageController._();

  static const String _languageKey = 'thriio_selected_language';

  static const Locale english = Locale('en');
  static const Locale french = Locale('fr');

  static const List<Locale> supportedLocales = [english, french];

  /// Thriio launches in France: French until the user picks English.
  static const Locale defaultLocale = french;

  Locale _locale = defaultLocale;

  Locale get locale => _locale;

  String get languageCode => _locale.languageCode;

  bool get isFrench => languageCode == 'fr';

  bool get isEnglish => languageCode == 'en';

  Future<void> initialize() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      final savedLanguage = preferences.getString(_languageKey);

      _locale = savedLanguage == 'en' ? english : defaultLocale;

      notifyListeners();
    } catch (error) {
      _locale = defaultLocale;
    }
  }

  Future<void> changeLanguage(String code) async {
    if (code != 'en' && code != 'fr') {
      return;
    }

    if (_locale.languageCode == code) {
      return;
    }

    _locale = Locale(code);

    notifyListeners();

    try {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString(_languageKey, code);
    } catch (error) {
      // The selected language remains active
      // for the current application session.
    }
  }
}
