import 'package:get/get.dart';

import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/ui/settings/settings_page.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<SettingsController>()) {
      Get.lazyPut<SettingsController>(
        () => SettingsController(
          Get.find<UserPreferenceRepository>(),
          Get.find<NewsRepository>(),
        ),
      );
    }
  }
}
