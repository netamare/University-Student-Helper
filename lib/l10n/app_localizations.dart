import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('am'),
    Locale('om'),
    Locale('ti'),
    Locale('so'),
    Locale('ar'),
    Locale('fr'),
    Locale('es'),
    Locale('pt'),
    Locale('de'),
    Locale('it'),
    Locale('tr'),
    Locale('ru'),
    Locale('zh'),
    Locale('ja'),
    Locale('ko'),
    Locale('hi'),
    Locale('bn'),
    Locale('ur'),
    Locale('sw'),
  ];

  static const languageNames = {
    'en': 'English',
    'am': 'Amharic',
    'om': 'Afaan Oromo',
    'ti': 'Tigrinya',
    'so': 'Somali',
    'ar': 'Arabic',
    'fr': 'French',
    'es': 'Spanish',
    'pt': 'Portuguese',
    'de': 'German',
    'it': 'Italian',
    'tr': 'Turkish',
    'ru': 'Russian',
    'zh': 'Chinese',
    'ja': 'Japanese',
    'ko': 'Korean',
    'hi': 'Hindi',
    'bn': 'Bengali',
    'ur': 'Urdu',
    'sw': 'Swahili',
  };

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  String get appName => _text('appName');
  String get dashboard => _text('dashboard');
  String get schedule => _text('schedule');
  String get assignments => _text('assignments');
  String get notes => _text('notes');
  String get profile => _text('profile');
  String get settings => _text('settings');
  String get signIn => _text('signIn');
  String get signUp => _text('signUp');
  String get forgotPassword => _text('forgotPassword');

  String _text(String key) {
    final map = _localized[locale.languageCode] ?? _localized['en']!;
    return map[key] ?? _localized['en']![key] ?? key;
  }

  static const _localized = {
    'en': {
      'appName': 'University Student Helper',
      'dashboard': 'Dashboard',
      'schedule': 'Schedule',
      'assignments': 'Assignments',
      'notes': 'Notes',
      'profile': 'Profile',
      'settings': 'Settings',
      'signIn': 'Sign In',
      'signUp': 'Create Account',
      'forgotPassword': 'Forgot Password',
    },
    'am': {'settings': 'ቅንብሮች', 'signIn': 'ግባ', 'signUp': 'መለያ ፍጠር'},
    'om': {'settings': 'Qindaa\'ina', 'signIn': 'Seeni'},
    'ti': {'settings': 'ቅጥዕታት', 'signIn': 'እቶ'},
    'so': {'settings': 'Dejinta', 'signIn': 'Gal'},
    'ar': {'settings': 'الإعدادات', 'signIn': 'تسجيل الدخول'},
    'fr': {'settings': 'Paramètres', 'signIn': 'Connexion'},
    'es': {'settings': 'Ajustes', 'signIn': 'Iniciar sesión'},
    'pt': {'settings': 'Definicoes', 'signIn': 'Entrar'},
    'de': {'settings': 'Einstellungen', 'signIn': 'Anmelden'},
    'it': {'settings': 'Impostazioni', 'signIn': 'Accedi'},
    'tr': {'settings': 'Ayarlar', 'signIn': 'Giris'},
    'ru': {'settings': 'Nastroiki', 'signIn': 'Voiti'},
    'zh': {'settings': 'Settings', 'signIn': 'Sign In'},
    'ja': {'settings': 'Settings', 'signIn': 'Sign In'},
    'ko': {'settings': 'Settings', 'signIn': 'Sign In'},
    'hi': {'settings': 'Settings', 'signIn': 'Sign In'},
    'bn': {'settings': 'Settings', 'signIn': 'Sign In'},
    'ur': {'settings': 'Settings', 'signIn': 'Sign In'},
    'sw': {'settings': 'Mipangilio', 'signIn': 'Ingia'},
  };
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (item) => item.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}
