class UserPreference {
  const UserPreference({
    required this.selectedCountryCode,
    required this.selectedLanguageCode,
    required this.followedProviderIds,
    required this.isOnboardingCompleted,
  });

  const UserPreference.empty()
    : selectedCountryCode = '',
      selectedLanguageCode = '',
      followedProviderIds = const <String>[],
      isOnboardingCompleted = false;

  final String selectedCountryCode;
  final String selectedLanguageCode;
  final List<String> followedProviderIds;
  final bool isOnboardingCompleted;

  UserPreference copyWith({
    String? selectedCountryCode,
    String? selectedLanguageCode,
    List<String>? followedProviderIds,
    bool? isOnboardingCompleted,
  }) {
    return UserPreference(
      selectedCountryCode: selectedCountryCode ?? this.selectedCountryCode,
      selectedLanguageCode: selectedLanguageCode ?? this.selectedLanguageCode,
      followedProviderIds: followedProviderIds ?? this.followedProviderIds,
      isOnboardingCompleted:
          isOnboardingCompleted ?? this.isOnboardingCompleted,
    );
  }
}
