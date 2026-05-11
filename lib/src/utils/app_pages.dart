import 'package:get/get.dart';

import 'package:news/src/ui/home/binding/home_binding.dart';
import 'package:news/src/ui/home/home_page.dart';
import 'package:news/src/ui/manage_sources/binding/manage_sources_binding.dart';
import 'package:news/src/ui/manage_sources/manage_sources_page.dart';
import 'package:news/src/ui/main/main_page.dart';
import 'package:news/src/ui/onboarding/binding/onboarding_binding.dart';
import 'package:news/src/ui/onboarding/onboarding_page.dart';
import 'package:news/src/ui/provider_detail/binding/provider_detail_binding.dart';
import 'package:news/src/ui/provider_detail/provider_detail_page.dart';
import 'package:news/src/ui/splash/splash_page.dart';
import 'package:news/src/ui/settings/binding/settings_binding.dart';
import 'package:news/src/ui/settings/settings_page.dart';

class AppPages {
  AppPages._();

  static const String splash = '/splash';
  static const String main = '/';
  static const String home = '/home';
  static const String onboarding = '/onboarding';
  static const String providerDetail = '/provider-detail';
  static const String manageSources = '/manage-sources';
  static const String settings = '/settings';

  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage(name: splash, page: () => const SplashPage()),
    GetPage(
      name: onboarding,
      page: () => const OnboardingPage(),
      binding: OnboardingBinding(),
    ),
    GetPage(name: main, page: () => const MainPage(), binding: HomeBinding()),
    GetPage(name: home, page: () => const HomePage(), binding: HomeBinding()),
    GetPage(
      name: providerDetail,
      page: () => const ProviderDetailPage(),
      binding: ProviderDetailBinding(),
    ),
    GetPage(
      name: manageSources,
      page: () => const ManageSourcesPage(),
      binding: ManageSourcesBinding(),
    ),
    GetPage(
      name: settings,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
    ),
  ];
}
