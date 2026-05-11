import 'package:get/get.dart';

import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/saved_article_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/ui/home/bloc/home_bloc.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HomeBloc>()) {
      Get.lazyPut<HomeBloc>(
        () => HomeBloc(
          Get.find<ProviderRepository>(),
          Get.find<UserPreferenceRepository>(),
          Get.find<NewsRepository>(),
          Get.find<SavedArticleRepository>(),
        ),
      );
    }
  }
}
