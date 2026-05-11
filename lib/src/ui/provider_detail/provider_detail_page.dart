import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/provider_detail/bloc/provider_detail_bloc.dart';
import 'package:news/src/ui/provider_detail/components/provider_category_chips.dart';
import 'package:news/src/ui/provider_detail/components/provider_detail_header.dart';
import 'package:news/src/ui/provider_detail/components/provider_detail_loading.dart';
import 'package:news/src/ui/widgets/articles/article_card.dart';
import 'package:news/src/ui/widgets/empty_state_view.dart';
import 'package:news/src/utils/article_launcher.dart';
import 'package:news/src/utils/app_colors.dart';

class ProviderDetailPage extends StatefulWidget {
  const ProviderDetailPage({super.key});

  @override
  State<ProviderDetailPage> createState() => _ProviderDetailPageState();
}

class _ProviderDetailPageState extends State<ProviderDetailPage> {
  late final ProviderDetailBloc _bloc;
  late final String _providerId;

  @override
  void initState() {
    super.initState();
    _bloc = Get.find<ProviderDetailBloc>();
    final arguments =
        Get.arguments as Map<String, dynamic>? ?? <String, dynamic>{};
    _providerId = arguments['providerId'] as String? ?? '';
    _bloc.load(_providerId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProviderDetailBloc>.value(
      value: _bloc,
      child: BlocBuilder<ProviderDetailBloc, ProviderDetailState>(
        builder: (context, state) {
          final provider = state.provider;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: provider == null ? null : Text(provider.name),
            ),
            body: Builder(
              builder: (context) {
                if (state.status == FetchStatus.initial ||
                    (state.status == FetchStatus.loading && provider == null)) {
                  return const ProviderDetailLoadingView();
                }

                if (provider == null) {
                  return EmptyStateView(
                    title: LocaleKey.error.tr,
                    subtitle:
                        state.errorMessage ?? LocaleKey.providerNoArticles.tr,
                  );
                }

                return Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: ProviderDetailHeader(
                        provider: provider,
                        isFollowing: state.isFollowing,
                        onFollowTap: _bloc.toggleFollow,
                      ),
                    ),
                    ProviderCategoryChips(
                      categories: provider.categories,
                      selectedCategoryId: state.selectedCategoryId,
                      onCategoryTap: _bloc.selectCategory,
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: state.status == FetchStatus.loading
                          ? const ProviderArticleLoadingList()
                          : _ProviderArticles(
                              state: state,
                              onRefresh: () => _bloc.selectCategory(
                                state.selectedCategoryId,
                                forceRefresh: true,
                              ),
                              onOpenArticle: _openArticle,
                              onBookmarkTap: _bloc.toggleBookmark,
                              onLoadMore: _bloc.loadMoreArticles,
                            ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openArticle(Article article) async {
    await ArticleLauncher.open(context, article);
  }
}

class _ProviderArticles extends StatelessWidget {
  const _ProviderArticles({
    required this.state,
    required this.onRefresh,
    required this.onOpenArticle,
    required this.onBookmarkTap,
    required this.onLoadMore,
  });

  final ProviderDetailState state;
  final Future<void> Function() onRefresh;
  final void Function(Article article) onOpenArticle;
  final void Function(Article article) onBookmarkTap;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final visibleArticles = state.articles
        .take(state.visibleArticleCount)
        .toList(growable: false);
    final hasMore = state.visibleArticleCount < state.articles.length;

    if (state.articles.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            EmptyStateView(
              title: LocaleKey.providerNoArticles.tr,
              subtitle: LocaleKey.homeNoArticlesTitle.tr,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: _ProviderArticleListView(
        articles: visibleArticles,
        savedArticleIds: state.savedArticleIds,
        hasMore: hasMore,
        onOpenArticle: onOpenArticle,
        onBookmarkTap: onBookmarkTap,
        onLoadMore: onLoadMore,
      ),
    );
  }
}

class _ProviderArticleListView extends StatefulWidget {
  const _ProviderArticleListView({
    required this.articles,
    required this.savedArticleIds,
    required this.hasMore,
    required this.onOpenArticle,
    required this.onBookmarkTap,
    required this.onLoadMore,
  });

  final List<Article> articles;
  final Set<String> savedArticleIds;
  final bool hasMore;
  final void Function(Article article) onOpenArticle;
  final void Function(Article article) onBookmarkTap;
  final VoidCallback onLoadMore;

  @override
  State<_ProviderArticleListView> createState() =>
      _ProviderArticleListViewState();
}

class _ProviderArticleListViewState extends State<_ProviderArticleListView> {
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
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        if (index == widget.articles.length) {
          return const _ProviderLoadMoreIndicator();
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
    );
  }

  void _handleScroll() {
    if (!widget.hasMore) return;
    if (!_scrollController.hasClients) return;
    final remainingDistance =
        _scrollController.position.maxScrollExtent -
        _scrollController.position.pixels;
    if (remainingDistance > 240) return;
    widget.onLoadMore();
  }
}

class _ProviderLoadMoreIndicator extends StatelessWidget {
  const _ProviderLoadMoreIndicator();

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
