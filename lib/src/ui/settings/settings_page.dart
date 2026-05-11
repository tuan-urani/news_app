import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_pages.dart';
import 'package:news/src/utils/app_styles.dart';

class SettingsController extends GetxController {
  SettingsController(this._preferenceRepository, this._newsRepository);

  final UserPreferenceRepository _preferenceRepository;
  final NewsRepository _newsRepository;

  Future<void> resetOnboarding() async {
    await _preferenceRepository.reset();
  }

  Future<void> clearCache() async {
    await _newsRepository.clearCache();
  }
}

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(LocaleKey.settingsTitle.tr)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _SettingsActionTile(
            icon: Icons.tune_rounded,
            title: Text(LocaleKey.settingsManageSources.tr),
            onTap: () => Get.toNamed(AppPages.manageSources),
          ),
          const SizedBox(height: 12),
          _SettingsActionTile(
            icon: Icons.cleaning_services_outlined,
            title: Text(LocaleKey.settingsClearCache.tr),
            onTap: () async {
              await controller.clearCache();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(LocaleKey.settingsCacheCleared.tr)),
              );
            },
          ),
          const SizedBox(height: 12),
          _SettingsActionTile(
            icon: Icons.restart_alt_rounded,
            iconColor: AppColors.error,
            iconBackgroundColor: AppColors.errorSoft,
            title: Text(LocaleKey.settingsResetOnboarding.tr),
            onTap: () async {
              await controller.resetOnboarding();
              Get.offAllNamed(AppPages.splash);
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor = AppColors.primary,
    this.iconBackgroundColor = AppColors.primarySoft,
  });

  final IconData icon;
  final Widget title;
  final VoidCallback onTap;
  final Color iconColor;
  final Color iconBackgroundColor;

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
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(icon, color: iconColor, size: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DefaultTextStyle(
                  style: AppStyles.bodyLarge(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  child: title,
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
