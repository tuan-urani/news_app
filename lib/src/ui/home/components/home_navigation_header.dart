import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/home/bloc/home_bloc.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class HomeNavigationHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const HomeNavigationHeader({
    required this.selectedTab,
    required this.hasTabSelection,
    required this.onTabSelected,
    required this.onSettingsTap,
    super.key,
  });

  final HomeTab selectedTab;
  final bool hasTabSelection;
  final ValueChanged<HomeTab> onTabSelected;
  final VoidCallback onSettingsTap;

  @override
  Size get preferredSize => const Size.fromHeight(108);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 56,
              child: Row(
                children: <Widget>[
                  Builder(
                    builder: (context) {
                      return IconButton(
                        tooltip: LocaleKey.homeOpenMenuTooltip.tr,
                        onPressed: Scaffold.of(context).openDrawer,
                        icon: const Icon(
                          Icons.menu_rounded,
                          color: AppColors.white,
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: Text(
                      LocaleKey.appName.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.h4(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Semantics(
                    label: LocaleKey.homeNotificationsTooltip.tr,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: LocaleKey.homeSettingsTooltip.tr,
                    onPressed: onSettingsTap,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: Row(
                children: <Widget>[
                  _HomeNavigationTab(
                    tab: HomeTab.site,
                    label: LocaleKey.homeSite.tr.toUpperCase(),
                    isSelected: hasTabSelection && selectedTab == HomeTab.site,
                    onTap: onTabSelected,
                  ),
                  _HomeNavigationTab(
                    tab: HomeTab.today,
                    label: LocaleKey.homeToday.tr.toUpperCase(),
                    isSelected: hasTabSelection && selectedTab == HomeTab.today,
                    onTap: onTabSelected,
                  ),
                  _HomeNavigationTab(
                    tab: HomeTab.trend,
                    label: LocaleKey.homeTrend.tr.toUpperCase(),
                    isSelected: hasTabSelection && selectedTab == HomeTab.trend,
                    onTap: onTabSelected,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeNavigationTab extends StatelessWidget {
  const _HomeNavigationTab({
    required this.tab,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final HomeTab tab;
  final String label;
  final bool isSelected;
  final ValueChanged<HomeTab> onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () => onTap(tab),
        child: Stack(
          children: <Widget>[
            Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.labelMedium(
                  color: isSelected ? AppColors.white : AppColors.primarySoft,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                right: 22,
                bottom: 0,
                left: 22,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const SizedBox(height: 3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
