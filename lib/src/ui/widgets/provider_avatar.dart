import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar({required this.provider, this.size = 44, super.key});

  final NewsProvider provider;
  final double size;

  @override
  Widget build(BuildContext context) {
    final logoUrl = provider.logoUrl.trim();
    if (logoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: logoUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, _, _) =>
              _InitialsAvatar(initials: provider.initials, size: size),
        ),
      );
    }

    return _InitialsAvatar(initials: provider.initials, size: size);
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentAlpha10),
      ),
      child: Text(
        initials,
        style: AppStyles.bodyMedium(
          color: AppColors.accent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
