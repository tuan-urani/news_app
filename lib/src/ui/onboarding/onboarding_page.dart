import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import 'package:news/src/core/model/fetch_status.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/onboarding/bloc/onboarding_bloc.dart';
import 'package:news/src/ui/onboarding/components/onboarding_step_header.dart';
import 'package:news/src/ui/widgets/provider_tile.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_pages.dart';
import 'package:news/src/utils/app_styles.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final OnboardingBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = Get.find<OnboardingBloc>()..load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingBloc>.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<OnboardingBloc, OnboardingState>(
            builder: (context, state) {
              if (state.status == FetchStatus.loading ||
                  state.status == FetchStatus.initial) {
                return const _OnboardingLoadingView();
              }

              if (state.status == FetchStatus.failure) {
                return _ErrorView(onRetry: _bloc.load);
              }

              return Column(
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: _StepBody(state: state),
                    ),
                  ),
                  _BottomActions(state: state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StepBody extends StatelessWidget {
  const _StepBody({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    switch (state.stepIndex) {
      case 0:
        return _CountryStep(state: state);
      default:
        return _ProviderStep(state: state);
    }
  }
}

class _CountryStep extends StatelessWidget {
  const _CountryStep({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        OnboardingStepHeader(
          title: LocaleKey.onboardingCountryTitle.tr,
          subtitle: LocaleKey.onboardingCountrySubtitle.tr,
        ),
        const SizedBox(height: 24),
        for (final country in state.countries) ...<Widget>[
          _SelectionTile(
            title: country.nativeName,
            subtitle: country.name,
            isSelected: state.selectedCountryCode == country.code,
            onTap: () => bloc.selectCountry(country.code),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ProviderStep extends StatelessWidget {
  const _ProviderStep({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        OnboardingStepHeader(
          title: LocaleKey.onboardingProvidersTitle.tr,
          subtitle: LocaleKey.onboardingProvidersSubtitle.tr,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: bloc.selectRecommended,
            icon: const Icon(Icons.done_all_rounded, size: 20),
            label: Text(
              LocaleKey.onboardingSelectRecommended.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final provider in state.providers) ...<Widget>[
          ProviderTile(
            provider: provider,
            isSelected: state.selectedProviderIds.contains(provider.id),
            onTap: () => bloc.toggleProvider(provider.id),
            trailing: _SelectionCheckbox(
              value: state.selectedProviderIds.contains(provider.id),
              onChanged: () => bloc.toggleProvider(provider.id),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.accentSoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.accent : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppStyles.bodyLarge(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppStyles.bodySmall(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _SelectionIndicator(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBloc>();
    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: state.isLastStep
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: bloc.previousStep,
                            child: Text(LocaleKey.onboardingBack.tr),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await bloc.complete(useRecommendedIfEmpty: true);
                              Get.offAllNamed(AppPages.main);
                            },
                            child: Text(LocaleKey.commonDone.tr),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () async {
                          await bloc.complete();
                          Get.offAllNamed(AppPages.main);
                        },
                        child: Text(LocaleKey.onboardingSkip.tr),
                      ),
                    ),
                  ],
                )
              : SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: bloc.nextStep,
                    child: Text(LocaleKey.onboardingContinue.tr),
                  ),
                ),
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.accent : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isSelected ? AppColors.accent : AppColors.border,
        ),
      ),
      child: isSelected
          ? const Icon(
              Icons.check_rounded,
              color: AppColors.textPrimary,
              size: 16,
            )
          : null,
    );
  }
}

class _SelectionCheckbox extends StatelessWidget {
  const _SelectionCheckbox({required this.value, required this.onChanged});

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

class _OnboardingLoadingView extends StatelessWidget {
  const _OnboardingLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemBuilder: (context, index) {
        if (index == 0) return const _OnboardingHeaderSkeleton();
        return const _OnboardingTileSkeleton();
      },
      separatorBuilder: (_, index) => SizedBox(height: index == 0 ? 24 : 12),
      itemCount: 5,
    );
  }
}

class _OnboardingHeaderSkeleton extends StatelessWidget {
  const _OnboardingHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SkeletonLine(widthFactor: 0.72, height: 20),
        SizedBox(height: 12),
        _SkeletonLine(widthFactor: 1, height: 14),
        SizedBox(height: 8),
        _SkeletonLine(widthFactor: 0.76, height: 14),
      ],
    );
  }
}

class _OnboardingTileSkeleton extends StatelessWidget {
  const _OnboardingTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SkeletonLine(widthFactor: 0.54, height: 14),
                  SizedBox(height: 10),
                  _SkeletonLine(widthFactor: 0.78, height: 12),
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
  const _SkeletonLine({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(999),
        ),
        child: SizedBox(height: height),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.errorSoft,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 28,
                  color: AppColors.error,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              LocaleKey.error.tr,
              style: AppStyles.titleMedium(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                onRetry();
              },
              child: Text(LocaleKey.commonRetry.tr),
            ),
          ],
        ),
      ),
    );
  }
}
