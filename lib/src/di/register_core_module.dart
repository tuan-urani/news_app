import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/saved_article_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';

Future<void> registerCoreModule() async {
  final preferences = await SharedPreferences.getInstance();
  Get.put<SharedPreferences>(preferences, permanent: true);

  Get.put<Dio>(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 12),
      ),
    ),
    permanent: true,
  );

  Get.lazyPut<ProviderRepository>(LocalProviderRepository.new, fenix: true);
  Get.lazyPut<UserPreferenceRepository>(
    () => SharedPreferencesUserPreferenceRepository(Get.find()),
    fenix: true,
  );
  Get.lazyPut<SavedArticleRepository>(
    () => SharedPreferencesSavedArticleRepository(Get.find()),
    fenix: true,
  );
  Get.lazyPut<NewsRepository>(
    () => RssNewsRepository(Get.find(), Get.find()),
    fenix: true,
  );
}
