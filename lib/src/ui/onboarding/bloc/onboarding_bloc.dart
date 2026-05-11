import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:news/src/core/model/country.dart';
import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';

class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = FetchStatus.initial,
    this.stepIndex = 0,
    this.countries = const <Country>[],
    this.providers = const <NewsProvider>[],
    this.selectedCountryCode = '',
    this.selectedLanguageCode = '',
    this.selectedProviderIds = const <String>[],
    this.errorMessage,
  });

  final FetchStatus status;
  final int stepIndex;
  final List<Country> countries;
  final List<NewsProvider> providers;
  final String selectedCountryCode;
  final String selectedLanguageCode;
  final List<String> selectedProviderIds;
  final String? errorMessage;

  bool get isLastStep => stepIndex == 1;

  OnboardingState copyWith({
    FetchStatus? status,
    int? stepIndex,
    List<Country>? countries,
    List<NewsProvider>? providers,
    String? selectedCountryCode,
    String? selectedLanguageCode,
    List<String>? selectedProviderIds,
    String? errorMessage,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      stepIndex: stepIndex ?? this.stepIndex,
      countries: countries ?? this.countries,
      providers: providers ?? this.providers,
      selectedCountryCode: selectedCountryCode ?? this.selectedCountryCode,
      selectedLanguageCode: selectedLanguageCode ?? this.selectedLanguageCode,
      selectedProviderIds: selectedProviderIds ?? this.selectedProviderIds,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    stepIndex,
    countries,
    providers,
    selectedCountryCode,
    selectedLanguageCode,
    selectedProviderIds,
    errorMessage,
  ];
}

class OnboardingBloc extends Cubit<OnboardingState> {
  OnboardingBloc(this._providerRepository, this._preferenceRepository)
    : super(const OnboardingState());

  final ProviderRepository _providerRepository;
  final UserPreferenceRepository _preferenceRepository;

  Future<void> load() async {
    emit(state.copyWith(status: FetchStatus.loading));
    try {
      final countries = await _providerRepository.getCountries();
      final country = countries.isEmpty ? null : countries.first;
      final countryCode = country?.code ?? '';
      final languageCode = _primaryLanguageCode(country, countryCode);
      final providers = await _providerRepository.getProviders(
        countryCode: countryCode,
        languageCode: languageCode,
      );
      emit(
        state.copyWith(
          status: FetchStatus.success,
          countries: countries,
          providers: providers,
          selectedCountryCode: countryCode,
          selectedLanguageCode: languageCode,
          selectedProviderIds: _recommendedProviderIds(providers),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: FetchStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> selectCountry(String countryCode) async {
    final country = _findCountry(countryCode);
    final languageCode = _primaryLanguageCode(country, countryCode);
    final providers = await _providerRepository.getProviders(
      countryCode: countryCode,
      languageCode: languageCode,
    );
    emit(
      state.copyWith(
        providers: providers,
        selectedCountryCode: countryCode,
        selectedLanguageCode: languageCode,
        selectedProviderIds: _recommendedProviderIds(providers),
      ),
    );
  }

  void toggleProvider(String providerId) {
    final selected = List<String>.from(state.selectedProviderIds);
    if (selected.contains(providerId)) {
      selected.remove(providerId);
    } else {
      selected.add(providerId);
    }
    emit(state.copyWith(selectedProviderIds: selected));
  }

  void selectRecommended() {
    emit(
      state.copyWith(
        selectedProviderIds: _recommendedProviderIds(state.providers),
      ),
    );
  }

  void nextStep() {
    if (state.isLastStep) return;
    emit(state.copyWith(stepIndex: state.stepIndex + 1));
  }

  void previousStep() {
    if (state.stepIndex <= 0) return;
    emit(state.copyWith(stepIndex: state.stepIndex - 1));
  }

  Future<void> complete({bool useRecommendedIfEmpty = true}) async {
    final providerIds =
        state.selectedProviderIds.isEmpty && useRecommendedIfEmpty
        ? _recommendedProviderIds(state.providers)
        : state.selectedProviderIds;
    await _preferenceRepository.saveOnboardingPreference(
      countryCode: state.selectedCountryCode,
      languageCode: state.selectedLanguageCode,
      followedProviderIds: providerIds,
    );
  }

  List<String> _recommendedProviderIds(List<NewsProvider> providers) {
    return providers
        .where((provider) => provider.isRecommended)
        .map((provider) => provider.id)
        .toList(growable: false);
  }

  Country? _findCountry(String countryCode) {
    for (final country in state.countries) {
      if (country.code == countryCode) return country;
    }
    return null;
  }

  String _primaryLanguageCode(Country? country, String countryCode) {
    final configuredCode = country?.defaultLanguageCode.trim() ?? '';
    if (configuredCode.isNotEmpty) return configuredCode;
    return countryCode.toLowerCase();
  }
}
