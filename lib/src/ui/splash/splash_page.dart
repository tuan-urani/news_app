import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/extensions/int_extensions.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/utils/app_pages.dart';
import 'package:news/src/utils/app_assets.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.94, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _animationController.forward();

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
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.primaryGradient()),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: const _SplashContent(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const _SplashLogo(),
        24.height,
        Text(
          LocaleKey.appName.tr,
          textAlign: TextAlign.center,
          style: AppStyles.h1(color: AppColors.white),
        ),
        32.height,
        Text(
          LocaleKey.commonLoading.tr,
          textAlign: TextAlign.center,
          style: AppStyles.bodyMedium(color: AppColors.white),
        ),
        16.height,
        const SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
          ),
        ),
      ],
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    final double logoSize = (MediaQuery.sizeOf(context).shortestSide * 0.34)
        .clamp(112.0, 148.0);

    return SizedBox.square(
      dimension: logoSize,
      child: ClipRRect(
        borderRadius: 28.borderRadiusAll,
        child: Image.asset(
          AppAssets.appIconPng,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
