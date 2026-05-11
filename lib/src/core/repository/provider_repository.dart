import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/country.dart';
import '../model/language.dart';
import '../model/news_provider.dart';

abstract class ProviderRepository {
  Future<List<Country>> getCountries();

  Future<List<Language>> getLanguages(String countryCode);

  Future<List<NewsProvider>> getProviders({
    required String countryCode,
    required String languageCode,
  });

  Future<NewsProvider?> getProviderById({
    required String countryCode,
    required String languageCode,
    required String providerId,
  });
}

class LocalProviderRepository implements ProviderRepository {
  static const String _countriesPath = 'assets/catalog/countries.json';

  @override
  Future<List<Country>> getCountries() async {
    final rawJson = await rootBundle.loadString(_countriesPath);
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    return (decoded['countries'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(Country.fromJson)
        .where((country) => country.code.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<List<Language>> getLanguages(String countryCode) async {
    final countries = await getCountries();
    final country = _firstWhereOrNull(
      countries,
      (item) => item.code == countryCode,
    );
    if (country == null) return const <Language>[];

    final languageCode = country.defaultLanguageCode.isNotEmpty
        ? country.defaultLanguageCode
        : country.code.toLowerCase();
    return <Language>[_languageFromCode(languageCode)];
  }

  @override
  Future<List<NewsProvider>> getProviders({
    required String countryCode,
    required String languageCode,
  }) async {
    final requestedLanguageCode = _catalogLanguageCode(
      countryCode: countryCode,
      languageCode: languageCode,
    );
    final path =
        'assets/catalog/providers_${countryCode.toLowerCase()}_$requestedLanguageCode.json';
    final rawJson = await rootBundle.loadString(path);
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final catalogCountryCode = decoded['countryCode'] as String? ?? countryCode;
    final catalogLanguageCode =
        decoded['languageCode'] as String? ?? requestedLanguageCode;

    return (decoded['providers'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(
          (json) => NewsProvider.fromJson(
            json,
            countryCode: catalogCountryCode,
            languageCode: catalogLanguageCode,
          ),
        )
        .where((provider) => provider.id.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<NewsProvider?> getProviderById({
    required String countryCode,
    required String languageCode,
    required String providerId,
  }) async {
    final providers = await getProviders(
      countryCode: countryCode,
      languageCode: languageCode,
    );
    return _firstWhereOrNull(providers, (item) => item.id == providerId);
  }

  Language _languageFromCode(String code) {
    switch (code) {
      case 'vn':
      case 'vi':
        return const Language(
          code: 'vn',
          name: 'Vietnamese',
          nativeName: 'Tiếng Việt',
        );
      case 'en':
        return const Language(
          code: 'en',
          name: 'English',
          nativeName: 'English',
        );
      case 'fr':
        return const Language(
          code: 'fr',
          name: 'French',
          nativeName: 'Français',
        );
      default:
        return Language(code: code, name: code.toUpperCase(), nativeName: code);
    }
  }

  String _catalogLanguageCode({
    required String countryCode,
    required String languageCode,
  }) {
    if (countryCode == 'VN' && (languageCode.isEmpty || languageCode == 'vi')) {
      return 'vn';
    }
    if (languageCode.isNotEmpty) return languageCode;
    return countryCode.toLowerCase();
  }

  T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T item) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}
