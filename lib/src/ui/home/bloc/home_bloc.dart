import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/core/model/saved_article.dart';
import 'package:news/src/core/model/user_preference.dart';
import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/saved_article_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';

enum HomeTab { site, today, trend }

class HomeState extends Equatable {
  const HomeState({
    this.status = FetchStatus.initial,
    this.selectedTab = HomeTab.site,
    this.isShowingSavedArticles = false,
    this.articleStatus = FetchStatus.initial,
    this.preference = const UserPreference.empty(),
    this.followedProviders = const <NewsProvider>[],
    this.feedArticles = const <Article>[],
    this.latestArticles = const <Article>[],
    this.trendingArticles = const <Article>[],
    this.todayVisibleCount = HomeBloc.initialVisibleArticleCount,
    this.trendVisibleCount = HomeBloc.initialVisibleArticleCount,
    this.savedArticles = const <SavedArticle>[],
    this.savedArticleIds = const <String>{},
    this.errorMessage,
  });

  final FetchStatus status;
  final HomeTab selectedTab;
  final bool isShowingSavedArticles;
  final FetchStatus articleStatus;
  final UserPreference preference;
  final List<NewsProvider> followedProviders;
  final List<Article> feedArticles;
  final List<Article> latestArticles;
  final List<Article> trendingArticles;
  final int todayVisibleCount;
  final int trendVisibleCount;
  final List<SavedArticle> savedArticles;
  final Set<String> savedArticleIds;
  final String? errorMessage;

  HomeState copyWith({
    FetchStatus? status,
    HomeTab? selectedTab,
    bool? isShowingSavedArticles,
    FetchStatus? articleStatus,
    UserPreference? preference,
    List<NewsProvider>? followedProviders,
    List<Article>? feedArticles,
    List<Article>? latestArticles,
    List<Article>? trendingArticles,
    int? todayVisibleCount,
    int? trendVisibleCount,
    List<SavedArticle>? savedArticles,
    Set<String>? savedArticleIds,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      selectedTab: selectedTab ?? this.selectedTab,
      isShowingSavedArticles:
          isShowingSavedArticles ?? this.isShowingSavedArticles,
      articleStatus: articleStatus ?? this.articleStatus,
      preference: preference ?? this.preference,
      followedProviders: followedProviders ?? this.followedProviders,
      feedArticles: feedArticles ?? this.feedArticles,
      latestArticles: latestArticles ?? this.latestArticles,
      trendingArticles: trendingArticles ?? this.trendingArticles,
      todayVisibleCount: todayVisibleCount ?? this.todayVisibleCount,
      trendVisibleCount: trendVisibleCount ?? this.trendVisibleCount,
      savedArticles: savedArticles ?? this.savedArticles,
      savedArticleIds: savedArticleIds ?? this.savedArticleIds,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    selectedTab,
    isShowingSavedArticles,
    articleStatus,
    preference,
    followedProviders,
    feedArticles,
    latestArticles,
    trendingArticles,
    todayVisibleCount,
    trendVisibleCount,
    savedArticles,
    savedArticleIds,
    errorMessage,
  ];
}

class HomeBloc extends Cubit<HomeState> {
  HomeBloc(
    this._providerRepository,
    this._preferenceRepository,
    this._newsRepository,
    this._savedArticleRepository,
  ) : super(const HomeState());

  static const int initialVisibleArticleCount = 20;
  static const int loadMoreArticleStep = 20;

  final ProviderRepository _providerRepository;
  final UserPreferenceRepository _preferenceRepository;
  final NewsRepository _newsRepository;
  final SavedArticleRepository _savedArticleRepository;

  Future<void> load({bool forceRefresh = false}) async {
    emit(state.copyWith(status: FetchStatus.loading));
    try {
      final preference = await _preferenceRepository.getPreference();
      final savedArticles = await _savedArticleRepository.getSavedArticles();
      final savedIds = savedArticles.map((item) => item.article.id).toSet();

      if (!preference.isOnboardingCompleted) {
        emit(
          state.copyWith(
            status: FetchStatus.success,
            preference: preference,
            savedArticles: savedArticles,
            savedArticleIds: savedIds,
          ),
        );
        return;
      }

      final providers = await _providerRepository.getProviders(
        countryCode: preference.selectedCountryCode,
        languageCode: preference.selectedLanguageCode,
      );
      final followedProviders = providers
          .where(
            (provider) => preference.followedProviderIds.contains(provider.id),
          )
          .toList(growable: false);
      final shouldResetArticles =
          forceRefresh || _hasProviderSelectionChanged(followedProviders);

      emit(
        state.copyWith(
          status: FetchStatus.success,
          preference: preference,
          followedProviders: followedProviders,
          savedArticles: savedArticles,
          savedArticleIds: savedIds,
          articleStatus: followedProviders.isEmpty
              ? FetchStatus.success
              : shouldResetArticles
              ? FetchStatus.initial
              : state.articleStatus,
          feedArticles: shouldResetArticles
              ? const <Article>[]
              : state.feedArticles,
          latestArticles: shouldResetArticles
              ? const <Article>[]
              : state.latestArticles,
          trendingArticles: shouldResetArticles
              ? const <Article>[]
              : state.trendingArticles,
          todayVisibleCount: shouldResetArticles
              ? initialVisibleArticleCount
              : state.todayVisibleCount,
          trendVisibleCount: shouldResetArticles
              ? initialVisibleArticleCount
              : state.trendVisibleCount,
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

  Future<void> selectTab(HomeTab tab) async {
    emit(state.copyWith(selectedTab: tab, isShowingSavedArticles: false));
    if (tab == HomeTab.today || tab == HomeTab.trend) {
      await loadArticles();
    }
  }

  Future<void> refreshCurrentTab() async {
    if (state.isShowingSavedArticles) {
      await reloadSavedArticles();
      return;
    }

    switch (state.selectedTab) {
      case HomeTab.site:
        await load(forceRefresh: true);
      case HomeTab.today:
      case HomeTab.trend:
        await loadArticles(forceRefresh: true);
    }
  }

  Future<void> showSavedArticles() async {
    final savedArticles = await _savedArticleRepository.getSavedArticles();
    emit(
      state.copyWith(
        isShowingSavedArticles: true,
        savedArticles: savedArticles,
        savedArticleIds: savedArticles.map((item) => item.article.id).toSet(),
      ),
    );
  }

  void hideSavedArticles() {
    emit(state.copyWith(isShowingSavedArticles: false));
  }

  Future<void> loadArticles({bool forceRefresh = false}) async {
    if (state.followedProviders.isEmpty) {
      emit(state.copyWith(articleStatus: FetchStatus.success));
      return;
    }

    if (!forceRefresh &&
        state.articleStatus == FetchStatus.success &&
        state.feedArticles.isNotEmpty) {
      return;
    }

    emit(state.copyWith(articleStatus: FetchStatus.loading));
    try {
      final articleGroups = await Future.wait(<Future<List<Article>>>[
        _newsRepository.getFeed(
          state.followedProviders,
          forceRefresh: forceRefresh,
        ),
        _newsRepository.getTrending(
          state.followedProviders,
          forceRefresh: forceRefresh,
        ),
      ]);
      final feedArticles = articleGroups[0];
      final trendingArticles = articleGroups[1];
      final latestArticles = List<Article>.from(feedArticles)
        ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

      emit(
        state.copyWith(
          articleStatus: FetchStatus.success,
          feedArticles: feedArticles,
          latestArticles: latestArticles,
          trendingArticles: trendingArticles,
          todayVisibleCount: initialVisibleArticleCount,
          trendVisibleCount: initialVisibleArticleCount,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          articleStatus: FetchStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void loadMoreCurrentTab() {
    switch (state.selectedTab) {
      case HomeTab.site:
        return;
      case HomeTab.today:
        _loadMoreToday();
      case HomeTab.trend:
        _loadMoreTrend();
    }
  }

  Future<void> reloadSavedArticles() async {
    final savedArticles = await _savedArticleRepository.getSavedArticles();
    emit(
      state.copyWith(
        savedArticles: savedArticles,
        savedArticleIds: savedArticles.map((item) => item.article.id).toSet(),
      ),
    );
  }

  Future<void> toggleBookmark(Article article) async {
    if (state.savedArticleIds.contains(article.id)) {
      await _savedArticleRepository.removeArticle(article.id);
    } else {
      await _savedArticleRepository.saveArticle(article);
    }
    final savedArticles = await _savedArticleRepository.getSavedArticles();
    emit(
      state.copyWith(
        savedArticles: savedArticles,
        savedArticleIds: savedArticles.map((item) => item.article.id).toSet(),
      ),
    );
  }

  bool _hasProviderSelectionChanged(List<NewsProvider> nextProviders) {
    final currentIds = state.followedProviders
        .map((provider) => provider.id)
        .toSet();
    final nextIds = nextProviders.map((provider) => provider.id).toSet();
    if (currentIds.length != nextIds.length) return true;
    return !currentIds.containsAll(nextIds);
  }

  void _loadMoreToday() {
    final nextVisibleCount = _nextVisibleCount(
      currentVisibleCount: state.todayVisibleCount,
      totalCount: state.feedArticles.length,
    );
    if (nextVisibleCount == state.todayVisibleCount) return;
    emit(state.copyWith(todayVisibleCount: nextVisibleCount));
  }

  void _loadMoreTrend() {
    final nextVisibleCount = _nextVisibleCount(
      currentVisibleCount: state.trendVisibleCount,
      totalCount: state.trendingArticles.length,
    );
    if (nextVisibleCount == state.trendVisibleCount) return;
    emit(state.copyWith(trendVisibleCount: nextVisibleCount));
  }

  int _nextVisibleCount({
    required int currentVisibleCount,
    required int totalCount,
  }) {
    if (currentVisibleCount >= totalCount) return currentVisibleCount;
    final nextVisibleCount = currentVisibleCount + loadMoreArticleStep;
    return nextVisibleCount > totalCount ? totalCount : nextVisibleCount;
  }
}
