import 'dart:ui';

import 'package:get/get.dart';

import 'lang_en.dart';
import 'lang_ja.dart';
import 'lang_vi.dart';

class TranslationManager extends Translations {
  static const Locale defaultLocale = Locale('en', 'US');
  static const Locale japaneseLocale = Locale('ja', 'JP');
  static const Locale vietnameseLocale = Locale('vi', 'VN');
  static const Locale fallbackLocale = Locale('en', 'US');
  static const String defaultLocaleCode = 'en_US';
  static const String japaneseLocaleCode = 'ja_JP';
  static const String vietnameseLocaleCode = 'vi_VN';
  static const List<Locale> appLocales = <Locale>[
    defaultLocale,
    japaneseLocale,
    vietnameseLocale,
  ];
  static const List<String> supportedLocaleCodes = <String>[
    defaultLocaleCode,
    japaneseLocaleCode,
    vietnameseLocaleCode,
  ];

  static Locale localeFromCode(String localeCode) {
    switch (localeCode) {
      case japaneseLocaleCode:
        return japaneseLocale;
      case vietnameseLocaleCode:
        return vietnameseLocale;
      case defaultLocaleCode:
      default:
        return defaultLocale;
    }
  }

  static String localeToCode(Locale locale) {
    if (locale.languageCode == japaneseLocale.languageCode) {
      return japaneseLocaleCode;
    }
    if (locale.languageCode == vietnameseLocale.languageCode) {
      return vietnameseLocaleCode;
    }
    return defaultLocaleCode;
  }

  @override
  Map<String, Map<String, String>> get keys => <String, Map<String, String>>{
    'en_US': enUs,
    'ja_JP': jaJp,
    'vi_VN': viVn,
  };
}
