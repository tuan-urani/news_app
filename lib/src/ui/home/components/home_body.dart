import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/home/bloc/home_bloc.dart';
import 'package:news/src/ui/widgets/articles/article_card.dart';
import 'package:news/src/ui/widgets/empty_state_view.dart';
import 'package:news/src/ui/widgets/provider_avatar.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({
    required this.state,
    required this.onRefresh,
    required this.onAddSources,
    required this.onOpenArticle,
    required this.onBookmarkTap,
    required this.onProviderTap,
    required this.onLoadMore,
    super.key,
  });

  final HomeState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddSources;
  final void Function(Article article) onOpenArticle;
  final void Function(Article article) onBookmarkTap;
  final void Function(String providerId) onProviderTap;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.status == FetchStatus.initial ||
        state.status == FetchStatus.loading) {
      return const _HomeLoadingList();
    }

    if (state.status == FetchStatus.failure) {
      return EmptyStateView(
        title: LocaleKey.error.tr,
        subtitle: state.errorMessage ?? LocaleKey.homeNoArticlesTitle.tr,
        actionLabel: LocaleKey.commonRetry.tr,
        onAction: onRefresh,
      );
    }

    if (state.isShowingSavedArticles) {
      return _HomeArticleList(
        status: FetchStatus.success,
        articles: state.savedArticles.map((item) => item.article).toList(),
        savedArticleIds: state.savedArticleIds,
        onRefresh: onRefresh,
        onOpenArticle: onOpenArticle,
        onBookmarkTap: onBookmarkTap,
        hasMore: false,
        emptyTitle: LocaleKey.homeNoSavedTitle.tr,
        emptySubtitle: LocaleKey.homeNoSavedSubtitle.tr,
      );
    }

    switch (state.selectedTab) {
      case HomeTab.site:
        return _HomeSiteList(
          state: state,
          onAddSources: onAddSources,
          onProviderTap: onProviderTap,
        );
      case HomeTab.today:
        return _HomeArticleList(
          status: state.articleStatus,
          articles: state.feedArticles
              .take(state.todayVisibleCount)
              .toList(growable: false),
          savedArticleIds: state.savedArticleIds,
          onRefresh: onRefresh,
          onOpenArticle: onOpenArticle,
          onBookmarkTap: onBookmarkTap,
          hasMore: state.todayVisibleCount < state.feedArticles.length,
          onLoadMore: onLoadMore,
        );
      case HomeTab.trend:
        return _HomeArticleList(
          status: state.articleStatus,
          articles: state.trendingArticles
              .take(state.trendVisibleCount)
              .toList(growable: false),
          savedArticleIds: state.savedArticleIds,
          onRefresh: onRefresh,
          onOpenArticle: onOpenArticle,
          onBookmarkTap: onBookmarkTap,
          hasMore: state.trendVisibleCount < state.trendingArticles.length,
          onLoadMore: onLoadMore,
        );
    }
  }
}

class _HomeSiteList extends StatelessWidget {
  const _HomeSiteList({
    required this.state,
    required this.onAddSources,
    required this.onProviderTap,
  });

  final HomeState state;
  final VoidCallback onAddSources;
  final void Function(String providerId) onProviderTap;

  @override
  Widget build(BuildContext context) {
    if (state.followedProviders.isEmpty) {
      return EmptyStateView(
        title: LocaleKey.homeNoSourcesTitle.tr,
        subtitle: LocaleKey.homeNoSourcesSubtitle.tr,
        actionLabel: LocaleKey.homeAddSources.tr,
        onAction: onAddSources,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemBuilder: (context, index) {
        final provider = state.followedProviders[index];
        return _HomeSourceTile(
          provider: provider,
          onTap: () => onProviderTap(provider.id),
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemCount: state.followedProviders.length,
    );
  }
}

class _HomeSourceTile extends StatelessWidget {
  const _HomeSourceTile({required this.provider, required this.onTap});

  final NewsProvider provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: <Widget>[
              ProviderAvatar(provider: provider, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  provider.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.bodyLarge(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textTertiary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeArticleList extends StatefulWidget {
  const _HomeArticleList({
    required this.status,
    required this.articles,
    required this.savedArticleIds,
    required this.onRefresh,
    required this.onOpenArticle,
    required this.onBookmarkTap,
    required this.hasMore,
    this.onLoadMore,
    this.emptyTitle,
    this.emptySubtitle,
  });

  final FetchStatus status;
  final List<Article> articles;
  final Set<String> savedArticleIds;
  final Future<void> Function() onRefresh;
  final void Function(Article article) onOpenArticle;
  final void Function(Article article) onBookmarkTap;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final String? emptyTitle;
  final String? emptySubtitle;

  @override
  State<_HomeArticleList> createState() => _HomeArticleListState();
}

class _HomeArticleListState extends State<_HomeArticleList> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.status == FetchStatus.initial ||
        widget.status == FetchStatus.loading) {
      return const _HomeLoadingList();
    }

    if (widget.status == FetchStatus.failure) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            SizedBox(height: MediaQuery.of(context).size.height * 0.18),
            EmptyStateView(
              title: LocaleKey.error.tr,
              subtitle: LocaleKey.homeNoArticlesTitle.tr,
              actionLabel: LocaleKey.commonRetry.tr,
              onAction: widget.onRefresh,
            ),
          ],
        ),
      );
    }

    if (widget.articles.isEmpty) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            SizedBox(height: MediaQuery.of(context).size.height * 0.18),
            EmptyStateView(
              title: widget.emptyTitle ?? LocaleKey.homeNoArticlesTitle.tr,
              subtitle:
                  widget.emptySubtitle ?? LocaleKey.homeNoSourcesSubtitle.tr,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          if (index == widget.articles.length) {
            return const _HomeLoadMoreIndicator();
          }

          final article = widget.articles[index];
          return ArticleCard(
            article: article,
            isSaved: widget.savedArticleIds.contains(article.id),
            onTap: () => widget.onOpenArticle(article),
            onBookmarkTap: () => widget.onBookmarkTap(article),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemCount: widget.articles.length + (widget.hasMore ? 1 : 0),
      ),
    );
  }

  void _handleScroll() {
    if (!widget.hasMore || widget.onLoadMore == null) return;
    if (!_scrollController.hasClients) return;
    final remainingDistance =
        _scrollController.position.maxScrollExtent -
        _scrollController.position.pixels;
    if (remainingDistance > 240) return;
    widget.onLoadMore?.call();
  }
}

class _HomeLoadMoreIndicator extends StatelessWidget {
  const _HomeLoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _HomeLoadingList extends StatelessWidget {
  const _HomeLoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, index) => const _HomeLoadingCard(),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemCount: 5,
    );
  }
}

class _HomeLoadingCard extends StatelessWidget {
  const _HomeLoadingCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const <Widget>[
            _HomeSkeletonBox(width: 104, height: 84),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _HomeSkeletonLine(widthFactor: 1),
                  SizedBox(height: 8),
                  _HomeSkeletonLine(widthFactor: 0.72),
                  SizedBox(height: 16),
                  _HomeSkeletonLine(widthFactor: 0.48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSkeletonBox extends StatelessWidget {
  const _HomeSkeletonBox({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(width: width, height: height),
    );
  }
}

class _HomeSkeletonLine extends StatelessWidget {
  const _HomeSkeletonLine({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(999),
        ),
        child: const SizedBox(height: 12),
      ),
    );
  }
}
