import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/locale/translation_manager.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_pages.dart';
import 'package:news/src/utils/app_styles.dart';

typedef LocaleUpdater = Future<void> Function(Locale locale);

class SettingsController extends GetxController {
  SettingsController(
    this._preferenceRepository, {
    LocaleUpdater? onLocaleChanged,
  }) : _onLocaleChanged = onLocaleChanged ?? Get.updateLocale;

  final UserPreferenceRepository _preferenceRepository;
  final LocaleUpdater _onLocaleChanged;
  final RxString selectedLocaleCode = TranslationManager.defaultLocaleCode.obs;

  static const List<String> localeCodes =
      TranslationManager.supportedLocaleCodes;

  @override
  void onInit() {
    super.onInit();
    unawaited(_loadSelectedLocale());
  }

  Future<void> updateLanguage(String? localeCode) async {
    if (localeCode == null || localeCode == selectedLocaleCode.value) return;
    selectedLocaleCode.value = localeCode;
    await _preferenceRepository.setAppLocaleCode(localeCode);
    unawaited(_onLocaleChanged(TranslationManager.localeFromCode(localeCode)));
  }

  Future<void> resetOnboarding() async {
    await _preferenceRepository.reset();
  }

  String languageName(String localeCode) {
    switch (localeCode) {
      case TranslationManager.japaneseLocaleCode:
        return LocaleKey.settingsLanguageJapanese.tr;
      case TranslationManager.vietnameseLocaleCode:
        return LocaleKey.settingsLanguageVietnamese.tr;
      case TranslationManager.defaultLocaleCode:
      default:
        return LocaleKey.settingsLanguageEnglish.tr;
    }
  }

  Future<void> _loadSelectedLocale() async {
    selectedLocaleCode.value = await _preferenceRepository.getAppLocaleCode();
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
          _SettingsLanguageTile(controller: controller),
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

class _SettingsLanguageTile extends StatelessWidget {
  const _SettingsLanguageTile({required this.controller});

  final SettingsController controller;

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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.language_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                LocaleKey.settingsLanguage.tr,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.bodyLarge(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 150,
              child: Obx(
                () => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedLocaleCode.value,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(8),
                    dropdownColor: AppColors.surface,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                    style: AppStyles.bodyMedium(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    items: SettingsController.localeCodes
                        .map(
                          (localeCode) => DropdownMenuItem<String>(
                            value: localeCode,
                            child: Text(
                              controller.languageName(localeCode),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: controller.updateLanguage,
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
