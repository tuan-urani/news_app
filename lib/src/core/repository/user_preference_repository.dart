import 'package:shared_preferences/shared_preferences.dart';

import '../model/user_preference.dart';
import '../../locale/translation_manager.dart';

abstract class UserPreferenceRepository {
  Future<UserPreference> getPreference();

  Future<String> getAppLocaleCode();

  Future<void> saveOnboardingPreference({
    required String countryCode,
    required String languageCode,
    required List<String> followedProviderIds,
  });

  Future<void> setAppLocaleCode(String localeCode);

  Future<void> setFollowedProviderIds(List<String> providerIds);

  Future<void> reset();
}

class SharedPreferencesUserPreferenceRepository
    implements UserPreferenceRepository {
  SharedPreferencesUserPreferenceRepository(this._preferences);

  static const String _countryKey = 'selected_country_code';
  static const String _languageKey = 'selected_language_code';
  static const String _followedProvidersKey = 'followed_provider_ids';
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _appLocaleKey = 'selected_app_locale_code';

  final SharedPreferences _preferences;

  @override
  Future<UserPreference> getPreference() async {
    final countryCode = _preferences.getString(_countryKey) ?? '';
    final languageCode = _normalizedLanguageCode(
      countryCode: countryCode,
      languageCode: _preferences.getString(_languageKey) ?? '',
    );
    return UserPreference(
      selectedCountryCode: countryCode,
      selectedLanguageCode: languageCode,
      followedProviderIds:
          _preferences.getStringList(_followedProvidersKey) ?? const <String>[],
      isOnboardingCompleted:
          _preferences.getBool(_onboardingCompletedKey) ?? false,
    );
  }

  @override
  Future<String> getAppLocaleCode() async {
    final localeCode = _preferences.getString(_appLocaleKey) ?? '';
    return TranslationManager.supportedLocaleCodes.contains(localeCode)
        ? localeCode
        : TranslationManager.defaultLocaleCode;
  }

  @override
  Future<void> saveOnboardingPreference({
    required String countryCode,
    required String languageCode,
    required List<String> followedProviderIds,
  }) async {
    final normalizedLanguageCode = _normalizedLanguageCode(
      countryCode: countryCode,
      languageCode: languageCode,
    );
    await _preferences.setString(_countryKey, countryCode);
    await _preferences.setString(_languageKey, normalizedLanguageCode);
    await _preferences.setStringList(
      _followedProvidersKey,
      followedProviderIds,
    );
    await _preferences.setBool(_onboardingCompletedKey, true);
  }

  @override
  Future<void> setAppLocaleCode(String localeCode) async {
    if (!TranslationManager.supportedLocaleCodes.contains(localeCode)) return;
    await _preferences.setString(_appLocaleKey, localeCode);
  }

  @override
  Future<void> setFollowedProviderIds(List<String> providerIds) async {
    await _preferences.setStringList(_followedProvidersKey, providerIds);
  }

  @override
  Future<void> reset() async {
    await _preferences.remove(_countryKey);
    await _preferences.remove(_languageKey);
    await _preferences.remove(_followedProvidersKey);
    await _preferences.remove(_onboardingCompletedKey);
  }

  String _normalizedLanguageCode({
    required String countryCode,
    required String languageCode,
  }) {
    if (countryCode.isEmpty) return languageCode;
    if (countryCode == 'VN' && (languageCode.isEmpty || languageCode == 'vi')) {
      return 'vn';
    }
    if (languageCode.isNotEmpty) return languageCode;
    return countryCode.toLowerCase();
  }
}
