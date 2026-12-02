import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('en'), Locale('fa')];
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  bool get isPersian => locale.languageCode == 'fa';

  String text(String key) => _translations[locale.languageCode]![key]!;

  String number(int value) {
    final digits = value.toString();
    if (!isPersian) return digits;
    return digits.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match[0]!)],
    );
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

const _translations = {
  'en': {
    'title': 'Snake',
    'play': 'Play',
    'mode': 'Game mode',
    'difficulty': 'Difficulty',
    'settings': 'Settings',
    'about': 'About',
    'classic': 'Classic',
    'endless': 'Endless',
    'easy': 'Easy',
    'normal': 'Normal',
    'hard': 'Hard',
    'score': 'Score',
    'highScore': 'High score',
    'pause': 'Pause',
    'paused': 'Paused',
    'resume': 'Resume',
    'restart': 'Restart',
    'mainMenu': 'Main menu',
    'gameOver': 'Game over',
    'victory': 'You win',
    'newHighScore': 'New high score',
    'back': 'Back',
    'fullscreen': 'Toggle fullscreen',
    'language': 'Language',
    'english': 'English',
    'persian': 'فارسی',
    'sound': 'Sound effects',
    'haptics': 'Haptic feedback',
    'directionButtons': 'On-screen direction buttons',
    'repository': 'GitHub repository',
    'license': 'Licensed under the Apache License 2.0.',
    'developedBy': 'Developed under the CODLIVO brand.',
    'tagline': 'Made with passion by CODLIVO.',
    'version': 'Version',
    'up': 'Up',
    'down': 'Down',
    'left': 'Left',
    'right': 'Right',
    'desktopHint': 'Arrows or WASD to move · Space to pause',
    'mobileHint': 'Swipe to turn',
    'repositoryUnavailable': 'Repository link is unavailable.',
    'repositoryError': 'Could not open the repository.',
  },
  'fa': {
    'title': 'مار',
    'play': 'بازی',
    'mode': 'حالت بازی',
    'difficulty': 'درجهٔ سختی',
    'settings': 'تنظیمات',
    'about': 'درباره',
    'classic': 'کلاسیک',
    'endless': 'بی‌پایان',
    'easy': 'آسان',
    'normal': 'معمولی',
    'hard': 'سخت',
    'score': 'امتیاز',
    'highScore': 'رکورد',
    'pause': 'مکث',
    'paused': 'بازی متوقف است',
    'resume': 'ادامه',
    'restart': 'شروع دوباره',
    'mainMenu': 'منوی اصلی',
    'gameOver': 'پایان بازی',
    'victory': 'برنده شدید',
    'newHighScore': 'رکورد جدید',
    'back': 'بازگشت',
    'fullscreen': 'تغییر حالت تمام‌صفحه',
    'language': 'زبان',
    'english': 'English',
    'persian': 'فارسی',
    'sound': 'جلوه‌های صوتی',
    'haptics': 'بازخورد لرزشی',
    'directionButtons': 'دکمه‌های جهت روی صفحه',
    'repository': 'مخزن گیت‌هاب',
    'license': 'با مجوز آپاچی ۲٫۰ منتشر شده است.',
    'developedBy': 'توسعه‌یافته تحت برند CODLIVO.',
    'tagline': 'با اشتیاق، ساختهٔ CODLIVO.',
    'version': 'نسخه',
    'up': 'بالا',
    'down': 'پایین',
    'left': 'چپ',
    'right': 'راست',
    'desktopHint': 'کلیدهای جهت یا WASD برای حرکت · فاصله برای مکث',
    'mobileHint': 'برای تغییر جهت، انگشت را بکشید',
    'repositoryUnavailable': 'پیوند مخزن در دسترس نیست.',
    'repositoryError': 'مخزن باز نشد.',
  },
};
