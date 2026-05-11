import 'package:flutter/material.dart';

import 'package:news/src/utils/app_colors.dart';

class ProviderDetailLoadingView extends StatelessWidget {
  const ProviderDetailLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _ProviderHeaderSkeleton(),
        ),
        _ProviderChipSkeletonList(),
        SizedBox(height: 8),
        Expanded(child: ProviderArticleLoadingList()),
      ],
    );
  }
}

class ProviderArticleLoadingList extends StatelessWidget {
  const ProviderArticleLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, _) => const _ProviderArticleSkeletonCard(),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemCount: 5,
    );
  }
}

class _ProviderHeaderSkeleton extends StatelessWidget {
  const _ProviderHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: const Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _SkeletonBox(width: 52, height: 52),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _SkeletonLine(widthFactor: 0.58),
                      SizedBox(height: 10),
                      _SkeletonLine(widthFactor: 0.42),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            _SkeletonLine(widthFactor: 1),
            SizedBox(height: 8),
            _SkeletonLine(widthFactor: 0.84),
            SizedBox(height: 14),
            _SkeletonBox(width: double.infinity, height: 44),
          ],
        ),
      ),
    );
  }
}

class _ProviderChipSkeletonList extends StatelessWidget {
  const _ProviderChipSkeletonList();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) => _SkeletonBox(
          width: switch (index) {
            0 => 86,
            1 => 112,
            _ => 74,
          },
          height: 36,
        ),
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemCount: 4,
      ),
    );
  }
}

class _ProviderArticleSkeletonCard extends StatelessWidget {
  const _ProviderArticleSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _SkeletonBox(width: 104, height: 84),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SkeletonLine(widthFactor: 1),
                  SizedBox(height: 8),
                  _SkeletonLine(widthFactor: 0.7),
                  SizedBox(height: 16),
                  _SkeletonLine(widthFactor: 0.42),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.width, required this.height});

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

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.widthFactor});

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
