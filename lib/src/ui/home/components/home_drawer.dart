import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({
    required this.onFavoriteArticles,
    required this.onAddSources,
    required this.onSettings,
    super.key,
  });

  final Future<void> Function() onFavoriteArticles;
  final Future<void> Function() onAddSources;
  final Future<void> Function() onSettings;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _HomeDrawerHeader(),
          Expanded(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  _HomeDrawerItem(
                    icon: Icons.star_rounded,
                    label: LocaleKey.homeFavoriteArticles.tr,
                    onTap: () => _handleTap(context, onFavoriteArticles),
                  ),
                  const SizedBox(height: 12),
                  _HomeDrawerItem(
                    icon: Icons.add_circle_outline_rounded,
                    label: LocaleKey.homeAddSources.tr,
                    onTap: () => _handleTap(context, onAddSources),
                  ),
                  const SizedBox(height: 12),
                  _HomeDrawerItem(
                    icon: Icons.settings_outlined,
                    label: LocaleKey.settingsTitle.tr,
                    onTap: () => _handleTap(context, onSettings),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleTap(
    BuildContext context,
    Future<void> Function() callback,
  ) async {
    Navigator.of(context).pop();
    await callback();
  }
}

class _HomeDrawerHeader extends StatelessWidget {
  const _HomeDrawerHeader();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: AppColors.primary,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, topPadding + 18, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const SizedBox(
                width: 52,
                height: 52,
                child: Icon(
                  Icons.article_rounded,
                  color: AppColors.textPrimary,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              LocaleKey.appName.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.titleMedium(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeDrawerItem extends StatelessWidget {
  const _HomeDrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(icon, color: AppColors.primary, size: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.bodyLarge(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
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
