import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/manage_sources/bloc/manage_sources_bloc.dart';
import 'package:news/src/ui/widgets/empty_state_view.dart';
import 'package:news/src/ui/widgets/provider_tile.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class ManageSourcesPage extends StatefulWidget {
  const ManageSourcesPage({super.key});

  @override
  State<ManageSourcesPage> createState() => _ManageSourcesPageState();
}

class _ManageSourcesPageState extends State<ManageSourcesPage> {
  late final ManageSourcesBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = Get.find<ManageSourcesBloc>()..load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ManageSourcesBloc>.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(LocaleKey.manageSourcesTitle.tr),
          actions: <Widget>[
            IconButton(
              tooltip: LocaleKey.onboardingSelectRecommended.tr,
              onPressed: _bloc.selectRecommended,
              icon: const Icon(
                Icons.playlist_add_check_rounded,
                color: AppColors.white,
              ),
            ),
          ],
        ),
        body: BlocBuilder<ManageSourcesBloc, ManageSourcesState>(
          builder: (context, state) {
            if (state.status == FetchStatus.initial ||
                state.status == FetchStatus.loading) {
              return const _ManageSourcesLoadingView();
            }

            if (state.status == FetchStatus.failure) {
              return EmptyStateView(
                title: LocaleKey.error.tr,
                subtitle:
                    state.errorMessage ?? LocaleKey.homeNoArticlesTitle.tr,
                actionLabel: LocaleKey.commonRetry.tr,
                onAction: _bloc.load,
              );
            }

            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _ManageSourcesSearchField(onChanged: _bloc.search),
                ),
                Expanded(
                  child: state.filteredProviders.isEmpty
                      ? EmptyStateView(
                          title: LocaleKey.homeNoArticlesTitle.tr,
                          subtitle: LocaleKey.manageSourcesSearchHint.tr,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemBuilder: (context, index) {
                            final provider = state.filteredProviders[index];
                            final isSelected = state.followedProviderIds
                                .contains(provider.id);
                            return ProviderTile(
                              provider: provider,
                              isSelected: isSelected,
                              onTap: () => _bloc.toggleProvider(provider.id),
                              trailing: _SourceCheckbox(
                                value: isSelected,
                                onChanged: () =>
                                    _bloc.toggleProvider(provider.id),
                              ),
                            );
                          },
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemCount: state.filteredProviders.length,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ManageSourcesSearchField extends StatelessWidget {
  const _ManageSourcesSearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: AppStyles.bodyMedium(color: AppColors.textPrimary),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),
        hintText: LocaleKey.manageSourcesSearchHint.tr,
      ),
    );
  }
}

class _SourceCheckbox extends StatelessWidget {
  const _SourceCheckbox({required this.value, required this.onChanged});

  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onChanged,
      radius: 24,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: value ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: value ? AppColors.accent : AppColors.border,
          ),
        ),
        child: value
            ? const Icon(
                Icons.check_rounded,
                color: AppColors.textPrimary,
                size: 18,
              )
            : null,
      ),
    );
  }
}

class _ManageSourcesLoadingView extends StatelessWidget {
  const _ManageSourcesLoadingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: _SearchSkeleton(),
        ),
        Expanded(
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemBuilder: (_, _) => const _SourceTileSkeleton(),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemCount: 6,
          ),
        ),
      ],
    );
  }
}

class _SearchSkeleton extends StatelessWidget {
  const _SearchSkeleton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: const SizedBox(height: 48, width: double.infinity),
    );
  }
}

class _SourceTileSkeleton extends StatelessWidget {
  const _SourceTileSkeleton();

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
          children: <Widget>[
            _SkeletonBox(size: 44),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SkeletonLine(widthFactor: 0.62),
                  SizedBox(height: 10),
                  _SkeletonLine(widthFactor: 1),
                  SizedBox(height: 8),
                  _SkeletonLine(widthFactor: 0.78),
                ],
              ),
            ),
            SizedBox(width: 12),
            _SkeletonBox(size: 24),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(width: size, height: size),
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
