import 'package:get/get.dart';

import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/saved_article_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/ui/provider_detail/bloc/provider_detail_bloc.dart';

class ProviderDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProviderDetailBloc>()) {
      Get.lazyPut<ProviderDetailBloc>(
        () => ProviderDetailBloc(
          Get.find<ProviderRepository>(),
          Get.find<UserPreferenceRepository>(),
          Get.find<NewsRepository>(),
          Get.find<SavedArticleRepository>(),
        ),
      );
    }
  }
}
