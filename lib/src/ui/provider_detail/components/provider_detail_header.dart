import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/widgets/provider_avatar.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class ProviderDetailHeader extends StatelessWidget {
  const ProviderDetailHeader({
    required this.provider,
    required this.isFollowing,
    required this.onFollowTap,
    super.key,
  });

  final NewsProvider provider;
  final bool isFollowing;
  final VoidCallback onFollowTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final showFollowLabel =
                constraints.maxWidth >= 300 && textScale <= 1.15;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ProviderAvatar(provider: provider, size: 52),
                    const SizedBox(width: 12),
                    Expanded(child: _ProviderHeaderText(provider: provider)),
                    const SizedBox(width: 12),
                    _ProviderFollowButton(
                      isFollowing: isFollowing,
                      showLabel: showFollowLabel,
                      onFollowTap: onFollowTap,
                    ),
                  ],
                ),
                if (provider.description.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    provider.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.bodyMedium(color: AppColors.textSecondary),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProviderHeaderText extends StatelessWidget {
  const _ProviderHeaderText({required this.provider});

  final NewsProvider provider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          provider.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.titleMedium(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          provider.websiteUrl,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.caption(color: AppColors.textTertiary),
        ),
      ],
    );
  }
}

class _ProviderFollowButton extends StatelessWidget {
  const _ProviderFollowButton({
    required this.isFollowing,
    required this.showLabel,
    required this.onFollowTap,
  });

  final bool isFollowing;
  final bool showLabel;
  final VoidCallback onFollowTap;

  @override
  Widget build(BuildContext context) {
    final label = isFollowing
        ? LocaleKey.providerUnfollow.tr
        : LocaleKey.providerFollow.tr;
    final icon = isFollowing
        ? Icons.check_circle_rounded
        : Icons.add_circle_outline_rounded;
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size(44, 44),
      padding: EdgeInsets.symmetric(horizontal: showLabel ? 14 : 0),
      backgroundColor: isFollowing ? AppColors.surface : AppColors.accent,
      foregroundColor: isFollowing ? AppColors.primary : AppColors.textPrimary,
      side: BorderSide(
        color: isFollowing ? AppColors.border : AppColors.accent,
      ),
    );

    if (!showLabel) {
      return Tooltip(
        message: label,
        child: OutlinedButton(
          onPressed: onFollowTap,
          style: style,
          child: Icon(icon, size: 20),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: onFollowTap,
      icon: Icon(icon, size: 20),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: style,
    );
  }
}
