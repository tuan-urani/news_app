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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ProviderAvatar(provider: provider, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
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
                  ),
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
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onFollowTap,
                icon: Icon(
                  isFollowing
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_outline_rounded,
                  size: 20,
                ),
                label: Text(
                  isFollowing
                      ? LocaleKey.providerUnfollow.tr
                      : LocaleKey.providerFollow.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  backgroundColor: isFollowing
                      ? AppColors.surface
                      : AppColors.accent,
                  foregroundColor: isFollowing
                      ? AppColors.primary
                      : AppColors.textPrimary,
                  side: BorderSide(
                    color: isFollowing ? AppColors.border : AppColors.accent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
