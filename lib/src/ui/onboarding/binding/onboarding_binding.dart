import 'package:get/get.dart';

import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/ui/onboarding/bloc/onboarding_bloc.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OnboardingBloc>()) {
      Get.lazyPut<OnboardingBloc>(
        () => OnboardingBloc(
          Get.find<ProviderRepository>(),
          Get.find<UserPreferenceRepository>(),
        ),
      );
    }
  }
}
