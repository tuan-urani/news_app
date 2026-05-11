import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/utils/app_pages.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      final preferenceRepository = Get.find<UserPreferenceRepository>();
      final preference = await preferenceRepository.getPreference();
      if (!mounted) return;
      Get.offNamed(
        preference.isOnboardingCompleted ? AppPages.main : AppPages.onboarding,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
