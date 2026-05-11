import 'package:get/get.dart';

import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/ui/manage_sources/bloc/manage_sources_bloc.dart';

class ManageSourcesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ManageSourcesBloc>()) {
      Get.lazyPut<ManageSourcesBloc>(
        () => ManageSourcesBloc(
          Get.find<ProviderRepository>(),
          Get.find<UserPreferenceRepository>(),
        ),
      );
    }
  }
}
