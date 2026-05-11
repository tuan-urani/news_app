import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';

class ManageSourcesState extends Equatable {
  const ManageSourcesState({
    this.status = FetchStatus.initial,
    this.providers = const <NewsProvider>[],
    this.filteredProviders = const <NewsProvider>[],
    this.followedProviderIds = const <String>[],
    this.searchQuery = '',
    this.errorMessage,
  });

  final FetchStatus status;
  final List<NewsProvider> providers;
  final List<NewsProvider> filteredProviders;
  final List<String> followedProviderIds;
  final String searchQuery;
  final String? errorMessage;

  ManageSourcesState copyWith({
    FetchStatus? status,
    List<NewsProvider>? providers,
    List<NewsProvider>? filteredProviders,
    List<String>? followedProviderIds,
    String? searchQuery,
    String? errorMessage,
  }) {
    return ManageSourcesState(
      status: status ?? this.status,
      providers: providers ?? this.providers,
      filteredProviders: filteredProviders ?? this.filteredProviders,
      followedProviderIds: followedProviderIds ?? this.followedProviderIds,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    providers,
    filteredProviders,
    followedProviderIds,
    searchQuery,
    errorMessage,
  ];
}

class ManageSourcesBloc extends Cubit<ManageSourcesState> {
  ManageSourcesBloc(this._providerRepository, this._preferenceRepository)
    : super(const ManageSourcesState());

  final ProviderRepository _providerRepository;
  final UserPreferenceRepository _preferenceRepository;

  Future<void> load() async {
    emit(state.copyWith(status: FetchStatus.loading));
    try {
      final preference = await _preferenceRepository.getPreference();
      final providers = await _providerRepository.getProviders(
        countryCode: preference.selectedCountryCode,
        languageCode: preference.selectedLanguageCode,
      );
      emit(
        state.copyWith(
          status: FetchStatus.success,
          providers: providers,
          filteredProviders: providers,
          followedProviderIds: preference.followedProviderIds,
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

  void search(String value) {
    final query = value.trim().toLowerCase();
    final filtered = query.isEmpty
        ? state.providers
        : state.providers
              .where(
                (provider) =>
                    provider.name.toLowerCase().contains(query) ||
                    provider.description.toLowerCase().contains(query),
              )
              .toList(growable: false);
    emit(state.copyWith(searchQuery: value, filteredProviders: filtered));
  }

  Future<void> toggleProvider(String providerId) async {
    final followed = List<String>.from(state.followedProviderIds);
    if (followed.contains(providerId)) {
      followed.remove(providerId);
    } else {
      followed.add(providerId);
    }
    await _preferenceRepository.setFollowedProviderIds(followed);
    emit(state.copyWith(followedProviderIds: followed));
  }

  Future<void> selectRecommended() async {
    final followed = state.providers
        .where((provider) => provider.isRecommended)
        .map((provider) => provider.id)
        .toList(growable: false);
    await _preferenceRepository.setFollowedProviderIds(followed);
    emit(state.copyWith(followedProviderIds: followed));
  }
}
