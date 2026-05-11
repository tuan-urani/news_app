import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/widgets/empty_state_view.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class HomeArticleSwipeReader extends StatefulWidget {
  const HomeArticleSwipeReader({
    required this.status,
    required this.articles,
    required this.savedArticleIds,
    required this.onRefresh,
    required this.onOpenArticle,
    required this.onBookmarkTap,
    required this.onShareArticle,
    required this.hasMore,
    this.onLoadMore,
    super.key,
  });

  final FetchStatus status;
  final List<Article> articles;
  final Set<String> savedArticleIds;
  final Future<void> Function() onRefresh;
  final void Function(Article article) onOpenArticle;
  final void Function(Article article) onBookmarkTap;
  final void Function(Article article) onShareArticle;
  final bool hasMore;
  final VoidCallback? onLoadMore;

  @override
  State<HomeArticleSwipeReader> createState() => _HomeArticleSwipeReaderState();
}

class _HomeArticleSwipeReaderState extends State<HomeArticleSwipeReader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  Animation<Offset>? _offsetAnimation;
  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  Size _cardSize = Size.zero;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(_handleAnimationTick);
  }

  @override
  void didUpdateWidget(covariant HomeArticleSwipeReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.articles.isEmpty) {
      _currentIndex = 0;
      _dragOffset = Offset.zero;
      return;
    }

    final shouldResetPosition =
        oldWidget.articles.isEmpty ||
        oldWidget.articles.first.id != widget.articles.first.id;
    if (shouldResetPosition) {
      _currentIndex = 0;
      _dragOffset = Offset.zero;
      return;
    }

    if (_currentIndex >= widget.articles.length) {
      _currentIndex = widget.articles.length - 1;
    }
  }

  @override
  void dispose() {
    _animationController
      ..removeListener(_handleAnimationTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.status == FetchStatus.initial ||
        widget.status == FetchStatus.loading) {
      return const _HomeSwipeLoadingView();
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
              title: LocaleKey.homeNoArticlesTitle.tr,
              subtitle: LocaleKey.homeNoSourcesSubtitle.tr,
            ),
          ],
        ),
      );
    }

    final currentArticle = widget.articles[_currentIndex];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                _cardSize = constraints.biggest;
                return _HomeSwipeCardStack(
                  currentArticle: currentArticle,
                  backgroundArticle: _backgroundArticle,
                  dragOffset: _dragOffset,
                  onVerticalDragStart: _handleDragStart,
                  onVerticalDragUpdate: _handleDragUpdate,
                  onVerticalDragEnd: _handleDragEnd,
                  onHorizontalDragStart: _handleDragStart,
                  onHorizontalDragUpdate: _handleHorizontalDragUpdate,
                  onHorizontalDragEnd: _handleHorizontalDragEnd,
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          _HomeSwipeActions(
            isSaved: widget.savedArticleIds.contains(currentArticle.id),
            onBookmarkTap: () => widget.onBookmarkTap(currentArticle),
            onOpenArticle: () => widget.onOpenArticle(currentArticle),
            onShareArticle: () => widget.onShareArticle(currentArticle),
          ),
        ],
      ),
    );
  }

  Article? get _backgroundArticle {
    final direction = _targetDirection;
    if (direction == null) return null;
    if (direction > 0 && _currentIndex < widget.articles.length - 1) {
      return widget.articles[_currentIndex + 1];
    }
    if (direction < 0 && _currentIndex > 0) {
      return widget.articles[_currentIndex - 1];
    }
    if (_dragOffset == Offset.zero &&
        _currentIndex < widget.articles.length - 1) {
      return widget.articles[_currentIndex + 1];
    }
    return null;
  }

  int? get _targetDirection {
    if (_dragOffset == Offset.zero) {
      if (_currentIndex < widget.articles.length - 1) return 1;
      if (_currentIndex > 0) return -1;
      return null;
    }

    if (_dragOffset.dx.abs() >= _dragOffset.dy.abs()) {
      return _dragOffset.dx < 0 ? 1 : -1;
    }
    return _dragOffset.dy < 0 ? 1 : -1;
  }

  void _handleDragStart(DragStartDetails details) {
    if (_isAnimating) return;
    _animationController.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_isAnimating) return;
    final nextOffset = _dragOffset.dy + details.delta.dy;
    final isBlockedAtTop = _currentIndex == 0 && nextOffset > 0;
    final isBlockedAtBottom =
        _currentIndex == widget.articles.length - 1 && nextOffset < 0;
    final delta = isBlockedAtTop || isBlockedAtBottom
        ? details.delta.dy * 0.24
        : details.delta.dy;

    setState(() => _dragOffset += Offset(0, delta));
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_isAnimating) return;

    final threshold = (_cardSize.height * 0.22).clamp(96.0, 180.0);
    final velocity = details.primaryVelocity ?? 0;
    final shouldMoveNext = _dragOffset.dy < -threshold || velocity < -700;
    final shouldMovePrevious = _dragOffset.dy > threshold || velocity > 700;

    if (shouldMoveNext && _currentIndex < widget.articles.length - 1) {
      unawaited(_completeSwipe(1, Axis.vertical));
      return;
    }

    if (shouldMovePrevious && _currentIndex > 0) {
      unawaited(_completeSwipe(-1, Axis.vertical));
      return;
    }

    if (shouldMovePrevious && _currentIndex == 0) {
      unawaited(_refreshFirstCard());
      return;
    }

    unawaited(_animateOffsetTo(Offset.zero));
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    if (_isAnimating) return;
    final nextOffset = _dragOffset.dx + details.delta.dx;
    final isBlockedAtPrevious = _currentIndex == 0 && nextOffset > 0;
    final isBlockedAtNext =
        _currentIndex == widget.articles.length - 1 && nextOffset < 0;
    final delta = isBlockedAtPrevious || isBlockedAtNext
        ? details.delta.dx * 0.24
        : details.delta.dx;

    setState(() => _dragOffset += Offset(delta, 0));
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    if (_isAnimating) return;

    final threshold = (_cardSize.width * 0.22).clamp(72.0, 160.0);
    final velocity = details.primaryVelocity ?? 0;
    final shouldMoveNext = _dragOffset.dx < -threshold || velocity < -700;
    final shouldMovePrevious = _dragOffset.dx > threshold || velocity > 700;

    if (shouldMoveNext && _currentIndex < widget.articles.length - 1) {
      unawaited(_completeSwipe(1, Axis.horizontal));
      return;
    }

    if (shouldMovePrevious && _currentIndex > 0) {
      unawaited(_completeSwipe(-1, Axis.horizontal));
      return;
    }

    unawaited(_animateOffsetTo(Offset.zero));
  }

  Future<void> _completeSwipe(int direction, Axis axis) async {
    _isAnimating = true;
    final targetOffset = axis == Axis.vertical
        ? Offset(0, direction > 0 ? -_cardSize.height : _cardSize.height)
        : Offset(direction > 0 ? -_cardSize.width : _cardSize.width, 0);
    await _animateOffsetTo(targetOffset);
    if (!mounted) return;

    setState(() {
      _currentIndex += direction;
      _dragOffset = Offset.zero;
      _isAnimating = false;
    });
    _maybeLoadMore(_currentIndex);
  }

  Future<void> _refreshFirstCard() async {
    _isAnimating = true;
    await _animateOffsetTo(Offset.zero);
    if (!mounted) return;
    _isAnimating = false;
    await widget.onRefresh();
  }

  Future<void> _animateOffsetTo(Offset targetOffset) async {
    _offsetAnimation = Tween<Offset>(begin: _dragOffset, end: targetOffset)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );
    await _animationController.forward(from: 0);
    _offsetAnimation = null;
    if (!mounted) return;
    setState(() => _dragOffset = targetOffset);
  }

  void _handleAnimationTick() {
    final animation = _offsetAnimation;
    if (animation == null || !mounted) return;
    setState(() => _dragOffset = animation.value);
  }

  void _maybeLoadMore(int index) {
    if (!widget.hasMore || widget.onLoadMore == null) return;
    if (index < widget.articles.length - 3) return;
    widget.onLoadMore?.call();
  }
}

class _HomeSwipeCardStack extends StatelessWidget {
  const _HomeSwipeCardStack({
    required this.currentArticle,
    required this.backgroundArticle,
    required this.dragOffset,
    required this.onVerticalDragStart,
    required this.onVerticalDragUpdate,
    required this.onVerticalDragEnd,
    required this.onHorizontalDragStart,
    required this.onHorizontalDragUpdate,
    required this.onHorizontalDragEnd,
  });

  final Article currentArticle;
  final Article? backgroundArticle;
  final Offset dragOffset;
  final GestureDragStartCallback onVerticalDragStart;
  final GestureDragUpdateCallback onVerticalDragUpdate;
  final GestureDragEndCallback onVerticalDragEnd;
  final GestureDragStartCallback onHorizontalDragStart;
  final GestureDragUpdateCallback onHorizontalDragUpdate;
  final GestureDragEndCallback onHorizontalDragEnd;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: onVerticalDragStart,
        onVerticalDragUpdate: onVerticalDragUpdate,
        onVerticalDragEnd: onVerticalDragEnd,
        onHorizontalDragStart: onHorizontalDragStart,
        onHorizontalDragUpdate: onHorizontalDragUpdate,
        onHorizontalDragEnd: onHorizontalDragEnd,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (backgroundArticle != null)
              Transform.scale(
                scale: 0.96,
                alignment: Alignment.bottomCenter,
                child: _HomeSwipeArticleCard(article: backgroundArticle!),
              ),
            Transform.translate(
              offset: dragOffset,
              child: _HomeSwipeArticleCard(article: currentArticle),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSwipeArticleCard extends StatelessWidget {
  const _HomeSwipeArticleCard({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxHeight = constraints.maxHeight;
          final panelHeight = maxHeight < 260
              ? maxHeight
              : (maxHeight * 0.72).clamp(260.0, maxHeight);
          final imageHeight = (panelHeight * 0.48).clamp(120.0, 260.0);

          return Stack(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: panelHeight,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(
                            width: double.infinity,
                            height: imageHeight,
                            child: _HomeSwipeArticleImage(article: article),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                16,
                              ),
                              child: _HomeSwipeArticleSummary(article: article),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: Text(
                  _formatDate(article.publishedAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.bodyMedium(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}

class _HomeSwipeArticleSummary extends StatelessWidget {
  const _HomeSwipeArticleSummary({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _HomeSwipeArticleMeta(article: article),
        const SizedBox(height: 8),
        Text(
          article.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.titleLarge(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (article.description.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              article.description,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.bodyMedium(color: AppColors.textSecondary),
            ),
          ),
        ] else
          const Spacer(),
      ],
    );
  }
}

class _HomeSwipeArticleImage extends StatelessWidget {
  const _HomeSwipeArticleImage({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final imageUrl = article.imageUrl?.trim() ?? '';
    if (imageUrl.isEmpty) return const _HomeSwipeArticlePlaceholder();

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (_, _) => const _HomeSwipeArticlePlaceholder(),
      errorWidget: (_, _, _) => const _HomeSwipeArticlePlaceholder(),
    );
  }
}

class _HomeSwipeArticlePlaceholder extends StatelessWidget {
  const _HomeSwipeArticlePlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.primaryBackgroundGradient(),
      ),
      child: const Center(
        child: Icon(
          Icons.article_outlined,
          color: AppColors.textTertiary,
          size: 48,
        ),
      ),
    );
  }
}

class _HomeSwipeArticleMeta extends StatelessWidget {
  const _HomeSwipeArticleMeta({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            article.providerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.labelMedium(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _HomeSwipeBadge(label: _categoryLabel(article.categoryId)),
      ],
    );
  }

  String _categoryLabel(String categoryId) {
    final label = categoryId.trim();
    if (label.isEmpty) return LocaleKey.homeToday.tr.toUpperCase();
    return label.toUpperCase();
  }
}

class _HomeSwipeBadge extends StatelessWidget {
  const _HomeSwipeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentAlpha10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.labelSmall(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _HomeSwipeActions extends StatelessWidget {
  const _HomeSwipeActions({
    required this.isSaved,
    required this.onBookmarkTap,
    required this.onOpenArticle,
    required this.onShareArticle,
  });

  final bool isSaved;
  final VoidCallback onBookmarkTap;
  final VoidCallback onOpenArticle;
  final VoidCallback onShareArticle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: <Widget>[
            _HomeSwipeActionButton(
              icon: isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              label: isSaved
                  ? LocaleKey.articleSaved.tr
                  : LocaleKey.articleSave.tr,
              color: isSaved ? AppColors.accent : AppColors.textSecondary,
              onTap: onBookmarkTap,
            ),
            _HomeSwipeActionButton(
              icon: Icons.open_in_new_rounded,
              label: LocaleKey.articleReadFull.tr,
              onTap: onOpenArticle,
            ),
            _HomeSwipeActionButton(
              icon: Icons.ios_share_rounded,
              label: LocaleKey.articleShare.tr,
              onTap: onShareArticle,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSwipeActionButton extends StatelessWidget {
  const _HomeSwipeActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.textSecondary,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 24, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.caption(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeSwipeLoadingView extends StatelessWidget {
  const _HomeSwipeLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: <Widget>[
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.border),
                ),
              ),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
          SizedBox(height: 12),
          SizedBox(
            height: 68,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
