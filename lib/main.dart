import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/core/theme/app_theme.dart';
import 'package:news/src/di/di_graph_setup.dart';
import 'package:news/src/locale/translation_manager.dart';
import 'package:news/src/utils/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependenciesGraph();
  final preferenceRepository = Get.find<UserPreferenceRepository>();
  final appLocaleCode = await preferenceRepository.getAppLocaleCode();
  runApp(App(initialLocale: TranslationManager.localeFromCode(appLocaleCode)));
}

class App extends StatelessWidget {
  const App({required this.initialLocale, super.key});

  final Locale initialLocale;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      initialRoute: AppPages.splash,
      getPages: AppPages.pages,
      translations: TranslationManager(),
      locale: initialLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
    );
  }
}
