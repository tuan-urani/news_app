import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/saved_article_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';

class ProviderDetailState extends Equatable {
  const ProviderDetailState({
    this.status = FetchStatus.initial,
    this.provider,
    this.selectedCategoryId = '',
    this.articles = const <Article>[],
    this.visibleArticleCount = ProviderDetailBloc.initialVisibleArticleCount,
    this.savedArticleIds = const <String>{},
    this.isFollowing = false,
    this.errorMessage,
  });

  final FetchStatus status;
  final NewsProvider? provider;
  final String selectedCategoryId;
  final List<Article> articles;
  final int visibleArticleCount;
  final Set<String> savedArticleIds;
  final bool isFollowing;
  final String? errorMessage;

  ProviderDetailState copyWith({
    FetchStatus? status,
    NewsProvider? provider,
    String? selectedCategoryId,
    List<Article>? articles,
    int? visibleArticleCount,
    Set<String>? savedArticleIds,
    bool? isFollowing,
    String? errorMessage,
  }) {
    return ProviderDetailState(
      status: status ?? this.status,
      provider: provider ?? this.provider,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      articles: articles ?? this.articles,
      visibleArticleCount: visibleArticleCount ?? this.visibleArticleCount,
      savedArticleIds: savedArticleIds ?? this.savedArticleIds,
      isFollowing: isFollowing ?? this.isFollowing,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    provider,
    selectedCategoryId,
    articles,
    visibleArticleCount,
    savedArticleIds,
    isFollowing,
    errorMessage,
  ];
}

class ProviderDetailBloc extends Cubit<ProviderDetailState> {
  ProviderDetailBloc(
    this._providerRepository,
    this._preferenceRepository,
    this._newsRepository,
    this._savedArticleRepository,
  ) : super(const ProviderDetailState());

  static const int initialVisibleArticleCount = 20;
  static const int loadMoreArticleStep = 20;
  static const int providerDetailArticleLimit = 100;

  final ProviderRepository _providerRepository;
  final UserPreferenceRepository _preferenceRepository;
  final NewsRepository _newsRepository;
  final SavedArticleRepository _savedArticleRepository;

  Future<void> load(String providerId) async {
    emit(state.copyWith(status: FetchStatus.loading));
    try {
      final preference = await _preferenceRepository.getPreference();
      final provider = await _providerRepository.getProviderById(
        countryCode: preference.selectedCountryCode,
        languageCode: preference.selectedLanguageCode,
        providerId: providerId,
      );
      final savedArticles = await _savedArticleRepository.getSavedArticles();
      final savedIds = savedArticles.map((item) => item.article.id).toSet();
      final category = provider?.latestCategory;

      emit(
        state.copyWith(
          status: FetchStatus.success,
          provider: provider,
          selectedCategoryId: category?.id ?? '',
          savedArticleIds: savedIds,
          isFollowing: preference.followedProviderIds.contains(providerId),
        ),
      );

      if (provider != null && category != null) {
        await selectCategory(category.id);
      }
    } catch (error) {
      emit(
        state.copyWith(
          status: FetchStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> selectCategory(
    String categoryId, {
    bool forceRefresh = false,
  }) async {
    final provider = state.provider;
    if (provider == null) return;
    final category = _firstWhereOrNull(
      provider.categories,
      (item) => item.id == categoryId,
    );
    if (category == null) return;

    emit(
      state.copyWith(
        status: FetchStatus.loading,
        selectedCategoryId: categoryId,
        visibleArticleCount: initialVisibleArticleCount,
      ),
    );
    final articles = await _newsRepository.getProviderArticles(
      provider: provider,
      category: category,
      forceRefresh: forceRefresh,
      limit: providerDetailArticleLimit,
    );
    emit(
      state.copyWith(
        status: FetchStatus.success,
        articles: articles,
        visibleArticleCount: initialVisibleArticleCount,
      ),
    );
  }

  void loadMoreArticles() {
    if (state.visibleArticleCount >= state.articles.length) return;
    final nextVisibleCount = state.visibleArticleCount + loadMoreArticleStep;
    emit(
      state.copyWith(
        visibleArticleCount: nextVisibleCount > state.articles.length
            ? state.articles.length
            : nextVisibleCount,
      ),
    );
  }

  Future<void> toggleFollow() async {
    final provider = state.provider;
    if (provider == null) return;
    final preference = await _preferenceRepository.getPreference();
    final followedIds = List<String>.from(preference.followedProviderIds);
    if (followedIds.contains(provider.id)) {
      followedIds.remove(provider.id);
    } else {
      followedIds.add(provider.id);
    }
    await _preferenceRepository.setFollowedProviderIds(followedIds);
    emit(state.copyWith(isFollowing: followedIds.contains(provider.id)));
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
        savedArticleIds: savedArticles.map((item) => item.article.id).toSet(),
      ),
    );
  }

  T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T item) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}
