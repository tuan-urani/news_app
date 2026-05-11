import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/core/model/country.dart';
import 'package:news/src/core/model/language.dart';
import 'package:news/src/core/model/news_provider.dart';
import 'package:news/src/core/model/provider_category.dart';
import 'package:news/src/core/model/saved_article.dart';
import 'package:news/src/core/model/user_preference.dart';
import 'package:news/src/core/repository/news_repository.dart';
import 'package:news/src/core/repository/provider_repository.dart';
import 'package:news/src/core/repository/saved_article_repository.dart';
import 'package:news/src/core/repository/user_preference_repository.dart';
import 'package:news/src/core/theme/app_theme.dart';
import 'package:news/src/locale/translation_manager.dart';
import 'package:news/src/ui/home/bloc/home_bloc.dart';
import 'package:news/src/ui/home/home_page.dart';
import 'package:news/src/ui/manage_sources/bloc/manage_sources_bloc.dart';
import 'package:news/src/ui/manage_sources/manage_sources_page.dart';
import 'package:news/src/ui/onboarding/bloc/onboarding_bloc.dart';
import 'package:news/src/ui/onboarding/onboarding_page.dart';
import 'package:news/src/ui/provider_detail/bloc/provider_detail_bloc.dart';
import 'package:news/src/ui/provider_detail/provider_detail_page.dart';
import 'package:news/src/ui/settings/settings_page.dart';
import 'package:news/src/ui/widgets/articles/article_card.dart';
import 'package:news/src/utils/article_launcher.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  testWidgets('Home renders top tabs without bottom navigation', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('SITE'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('TREND'), findsOneWidget);
    expect(find.text('VnExpress'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('Home top tabs switch between today and trend content', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.text('TODAY'));
    await tester.pumpAndSettle();

    expect(find.text('Today article'), findsOneWidget);
    expect(find.text('01/01/2026'), findsOneWidget);
    expect(find.text('00:00 · 01/01/2026'), findsNothing);

    await tester.tap(find.text('TREND'));
    await tester.pumpAndSettle();

    expect(find.text('Trend article'), findsOneWidget);
  });

  testWidgets('Home today and trend render drag swipe reader actions', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.text('TODAY'));
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsNothing);
    expect(find.byType(ArticleCard), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Read full'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);

    await tester.tap(find.text('TREND'));
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsNothing);
    expect(find.text('Trend article'), findsOneWidget);
  });

  testWidgets('Home drag swipe reader advances to next article', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, newsRepository: _PagedNewsRepository());

    await tester.tap(find.text('TODAY'));
    await tester.pumpAndSettle();

    expect(find.text('Today article 1'), findsOneWidget);

    await tester.drag(find.text('Today article 1'), const Offset(0, -520));
    await tester.pumpAndSettle();

    expect(find.text('Today article 2'), findsOneWidget);
  });

  testWidgets('Home horizontal swipe reader supports next and previous', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester, newsRepository: _PagedNewsRepository());

    await tester.tap(find.text('TODAY'));
    await tester.pumpAndSettle();

    expect(find.text('Today article 1'), findsOneWidget);

    await tester.drag(find.text('Today article 1'), const Offset(-520, 0));
    await tester.pumpAndSettle();

    expect(find.text('Today article 2'), findsOneWidget);

    await tester.drag(find.text('Today article 2'), const Offset(520, 0));
    await tester.pumpAndSettle();

    expect(find.text('Today article 1'), findsOneWidget);
  });

  testWidgets('Home drawer shows only implemented actions', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Favorite Articles'), findsOneWidget);
    expect(find.text('Add sources'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Rate this app'), findsNothing);
    expect(find.text('Share this app'), findsNothing);
    expect(find.text('Contact us'), findsNothing);
    expect(find.text('About us'), findsNothing);
  });

  testWidgets('Home drawer favorite action shows saved articles', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorite Articles'));
    await tester.pumpAndSettle();

    expect(find.text('Favorite Articles'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsNothing);
    expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
    expect(find.byIcon(Icons.settings_outlined), findsNothing);
    expect(find.text('SITE'), findsNothing);
    expect(find.text('TODAY'), findsNothing);
    expect(find.text('TREND'), findsNothing);
    expect(find.text('Saved article'), findsOneWidget);
    expect(find.byType(ArticleCard), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.text('SITE'), findsOneWidget);
  });

  testWidgets('Home renders on compact widths with larger text scale', (
    WidgetTester tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in <double>[320, 390, 430]) {
      await tester.binding.setSurfaceSize(Size(width, 801));
      Get.reset();
      Get.testMode = true;

      await _pumpHome(tester, textScaleFactor: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    }
  });

  testWidgets('Home drawer opens on compact widths with larger text scale', (
    WidgetTester tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in <double>[320, 390, 430]) {
      await tester.binding.setSurfaceSize(Size(width, 801));
      Get.reset();
      Get.testMode = true;

      await _pumpHome(tester, textScaleFactor: 1.3);
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    }
  });

  test(
    'RSS repository trend falls back to latest RSS when trend is missing',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final requestedUrls = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requestedUrls.add(options.uri.toString());
              handler.resolve(
                Response<String>(
                  requestOptions: options,
                  statusCode: 200,
                  data: _trendRssXml,
                ),
              );
            },
          ),
        );
      final repository = RssNewsRepository(dio, preferences);

      final articles = await repository.getTrending(
        _providers,
        forceRefresh: true,
      );

      expect(articles.map((article) => article.title), <String>[
        'Trend article',
      ]);
      expect(requestedUrls, <String>[
        'https://vnexpress.net/rss/tin-xem-nhieu.rss',
        'https://thanhnien.vn/rss/home.rss',
      ]);
    },
  );

  test('RSS repository decodes HTML entities in article text', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<String>(
                requestOptions: options,
                statusCode: 200,
                data: _encodedRssXml,
              ),
            );
          },
        ),
      );
    final repository = RssNewsRepository(dio, preferences);

    final articles = await repository.getProviderArticles(
      provider: _providers.first,
      category: _providers.first.latestCategory!,
      forceRefresh: true,
    );

    expect(articles.single.title, 'Thông báo thi tốt nghiệp');
    expect(articles.single.description, 'Cựu Thủ tướng Thái Lan');
  });

  test('HomeBloc load more reveals article batches locally', () async {
    final bloc = HomeBloc(
      _FakeProviderRepository(),
      _FakeUserPreferenceRepository(),
      _PagedNewsRepository(),
      _FakeSavedArticleRepository(),
    );

    await bloc.load();
    await bloc.selectTab(HomeTab.today);

    expect(bloc.state.feedArticles.length, 25);
    expect(bloc.state.todayVisibleCount, 20);

    bloc.loadMoreCurrentTab();

    expect(bloc.state.todayVisibleCount, 25);

    bloc.loadMoreCurrentTab();

    expect(bloc.state.todayVisibleCount, 25);

    await bloc.selectTab(HomeTab.trend);

    expect(bloc.state.trendingArticles.length, 25);
    expect(bloc.state.trendVisibleCount, 20);

    bloc.loadMoreCurrentTab();

    expect(bloc.state.trendVisibleCount, 25);

    await bloc.close();
  });

  test(
    'ProviderDetailBloc fetches up to 100 and reveals batches locally',
    () async {
      final repository = _ProviderDetailNewsRepository();
      final bloc = ProviderDetailBloc(
        _FakeProviderRepository(),
        _FakeUserPreferenceRepository(),
        repository,
        _FakeSavedArticleRepository(),
      );

      await bloc.load('vnexpress');

      expect(repository.requestedLimit, 100);
      expect(bloc.state.articles.length, 45);
      expect(bloc.state.visibleArticleCount, 20);

      bloc.loadMoreArticles();

      expect(bloc.state.visibleArticleCount, 40);

      bloc.loadMoreArticles();

      expect(bloc.state.visibleArticleCount, 45);

      bloc.loadMoreArticles();

      expect(bloc.state.visibleArticleCount, 45);

      await bloc.close();
    },
  );

  test('Onboarding derives the catalog language from country', () async {
    final preferenceRepository = _RecordingUserPreferenceRepository();
    final bloc = OnboardingBloc(
      _FakeProviderRepository(),
      preferenceRepository,
    );

    await bloc.load();

    expect(bloc.state.selectedCountryCode, 'VN');
    expect(bloc.state.selectedLanguageCode, 'vn');
    expect(bloc.state.stepIndex, 0);
    expect(bloc.state.isLastStep, isFalse);

    bloc.nextStep();

    expect(bloc.state.stepIndex, 1);
    expect(bloc.state.isLastStep, isTrue);

    bloc.nextStep();

    expect(bloc.state.stepIndex, 1);

    await bloc.complete();

    expect(preferenceRepository.savedCountryCode, 'VN');
    expect(preferenceRepository.savedLanguageCode, 'vn');

    await bloc.close();
  });

  testWidgets('Onboarding renders themed country and provider steps', (
    WidgetTester tester,
  ) async {
    await _pumpOnboarding(tester);

    expect(find.text('Choose your country'), findsOneWidget);
    expect(find.text('Việt Nam'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Follow news sources'), findsOneWidget);
    expect(find.text('Select recommended'), findsOneWidget);
    expect(find.text('VnExpress'), findsOneWidget);
    expect(find.text('Thanh Niên'), findsOneWidget);
    expect(find.text('Skip for now'), findsNothing);
  });

  testWidgets('Onboarding renders on compact widths with larger text scale', (
    WidgetTester tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in <double>[320, 390, 430]) {
      await tester.binding.setSurfaceSize(Size(width, 801));
      Get.reset();
      Get.testMode = true;

      await _pumpOnboarding(tester, textScaleFactor: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.byType(OnboardingPage), findsOneWidget);
    }
  });

  test('LocalProviderRepository loads all country catalogs', () async {
    final repository = LocalProviderRepository();

    final countries = await repository.getCountries();
    final countryCodes = countries.map((country) => country.code).toSet();
    const expectedProviderCounts = <String, int>{
      'VN': 4,
      'US': 5,
      'UK': 4,
      'CA': 3,
      'AU': 5,
      'DE': 4,
      'FR': 3,
      'JP': 3,
      'KR': 3,
    };

    expect(countryCodes, containsAll(expectedProviderCounts.keys));

    for (final entry in expectedProviderCounts.entries) {
      final providers = await repository.getProviders(
        countryCode: entry.key,
        languageCode: entry.key.toLowerCase(),
      );

      expect(providers, hasLength(entry.value));
      expect(
        providers.every((provider) => provider.latestCategory != null),
        true,
      );
    }
  });

  testWidgets('Manage sources renders search and provider selection', (
    WidgetTester tester,
  ) async {
    await _pumpManageSources(tester);

    expect(find.text('Manage sources'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('VnExpress'), findsOneWidget);
    expect(find.text('Thanh Niên'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Thanh');
    await tester.pumpAndSettle();

    expect(find.text('VnExpress'), findsNothing);
    expect(find.text('Thanh Niên'), findsOneWidget);
  });

  testWidgets(
    'Manage sources renders on compact widths with larger text scale',
    (WidgetTester tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final width in <double>[320, 390, 430]) {
        await tester.binding.setSurfaceSize(Size(width, 801));
        Get.reset();
        Get.testMode = true;

        await _pumpManageSources(tester, textScaleFactor: 1.3);

        expect(tester.takeException(), isNull);
        expect(find.byType(TextField), findsOneWidget);
      }
    },
  );

  testWidgets('Settings renders themed actions and language dropdown', (
    WidgetTester tester,
  ) async {
    await _pumpSettings(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Manage sources'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Reset onboarding'), findsOneWidget);
    expect(find.text('Clear article cache'), findsNothing);
  });

  testWidgets('Settings switches app language from dropdown', (
    WidgetTester tester,
  ) async {
    final preferenceRepository = _FakeUserPreferenceRepository();
    Locale? updatedLocale;

    await _pumpSettings(
      tester,
      preferenceRepository: preferenceRepository,
      onLocaleChanged: (locale) async {
        updatedLocale = locale;
      },
    );

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Japanese').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(preferenceRepository.appLocaleCode, 'ja_JP');
    expect(updatedLocale?.languageCode, 'ja');
    expect(updatedLocale?.countryCode, 'JP');
    expect(find.text('Japanese'), findsWidgets);
  });

  testWidgets('Settings renders on compact widths with larger text scale', (
    WidgetTester tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in <double>[320, 390, 430]) {
      await tester.binding.setSurfaceSize(Size(width, 801));
      Get.reset();
      Get.testMode = true;

      await _pumpSettings(tester, textScaleFactor: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.byType(SettingsPage), findsOneWidget);
    }
  });

  testWidgets('Provider detail renders header categories and articles', (
    WidgetTester tester,
  ) async {
    await _pumpProviderDetail(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('VnExpress'),
      ),
      findsOneWidget,
    );
    expect(find.text('VnExpress'), findsNWidgets(2));
    expect(find.text('Follow'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(OutlinedButton, 'Follow')).width,
      lessThan(140),
    );
    expect(find.text('Latest'), findsOneWidget);
    expect(find.text('Trend'), findsOneWidget);
    expect(find.text('Detail article 1'), findsOneWidget);
  });

  testWidgets(
    'Provider detail renders on compact widths with larger text scale',
    (WidgetTester tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final width in <double>[320, 390, 430]) {
        await tester.binding.setSurfaceSize(Size(width, 801));
        Get.reset();
        Get.testMode = true;

        await _pumpProviderDetail(tester, textScaleFactor: 1.3);

        expect(tester.takeException(), isNull);
        expect(find.byType(ProviderDetailPage), findsOneWidget);
      }
    },
  );

  testWidgets('Article launcher ignores dismissed in-app browser result', (
    WidgetTester tester,
  ) async {
    final launcher = _FakeUrlLauncherPlatform(response: false);
    final previousPlatform = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previousPlatform);

    await _pumpArticleLauncher(tester, _todayArticle);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(launcher.launchCount, 1);
    expect(launcher.requestedMode, PreferredLaunchMode.inAppBrowserView);
    expect(find.text('Could not open this article.'), findsNothing);
  });

  testWidgets('Article launcher shows error when browser handoff throws', (
    WidgetTester tester,
  ) async {
    final launcher = _FakeUrlLauncherPlatform(throwOnLaunch: true);
    final previousPlatform = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previousPlatform);

    await _pumpArticleLauncher(tester, _todayArticle);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(launcher.launchCount, 1);
    expect(find.text('Could not open this article.'), findsOneWidget);
  });
}

Future<void> _pumpHome(
  WidgetTester tester, {
  double textScaleFactor = 1,
  NewsRepository? newsRepository,
}) async {
  Get.put<HomeBloc>(
    HomeBloc(
      _FakeProviderRepository(),
      _FakeUserPreferenceRepository(),
      newsRepository ?? _FakeNewsRepository(),
      _FakeSavedArticleRepository(),
    ),
  );

  await tester.pumpWidget(
    GetMaterialApp(
      translations: TranslationManager(),
      locale: TranslationManager.defaultLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
      theme: AppTheme.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScaleFactor)),
          child: child!,
        );
      },
      home: const HomePage(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpOnboarding(
  WidgetTester tester, {
  double textScaleFactor = 1,
}) async {
  Get.put<OnboardingBloc>(
    OnboardingBloc(_FakeProviderRepository(), _FakeUserPreferenceRepository()),
  );

  await tester.pumpWidget(
    GetMaterialApp(
      translations: TranslationManager(),
      locale: TranslationManager.defaultLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
      theme: AppTheme.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScaleFactor)),
          child: child!,
        );
      },
      home: const OnboardingPage(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpManageSources(
  WidgetTester tester, {
  double textScaleFactor = 1,
}) async {
  Get.put<ManageSourcesBloc>(
    ManageSourcesBloc(
      _FakeProviderRepository(),
      _FakeUserPreferenceRepository(),
    ),
  );

  await tester.pumpWidget(
    GetMaterialApp(
      translations: TranslationManager(),
      locale: TranslationManager.defaultLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
      theme: AppTheme.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScaleFactor)),
          child: child!,
        );
      },
      home: const ManageSourcesPage(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  double textScaleFactor = 1,
  UserPreferenceRepository? preferenceRepository,
  LocaleUpdater? onLocaleChanged,
}) async {
  final repository = preferenceRepository ?? _FakeUserPreferenceRepository();
  Get.put<SettingsController>(
    SettingsController(repository, onLocaleChanged: onLocaleChanged),
  );

  await tester.pumpWidget(
    GetMaterialApp(
      translations: TranslationManager(),
      locale: TranslationManager.defaultLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
      theme: AppTheme.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScaleFactor)),
          child: child!,
        );
      },
      home: const SettingsPage(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpProviderDetail(
  WidgetTester tester, {
  double textScaleFactor = 1,
}) async {
  Get.put<ProviderDetailBloc>(
    ProviderDetailBloc(
      _ProviderDetailProviderRepository(),
      _FakeUserPreferenceRepository(),
      _ProviderDetailNewsRepository(),
      _FakeSavedArticleRepository(),
    ),
  );

  await tester.pumpWidget(
    GetMaterialApp(
      translations: TranslationManager(),
      locale: TranslationManager.defaultLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
      theme: AppTheme.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScaleFactor)),
          child: child!,
        );
      },
      home: const ProviderDetailPage(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpArticleLauncher(WidgetTester tester, Article article) async {
  await tester.pumpWidget(
    GetMaterialApp(
      translations: TranslationManager(),
      locale: TranslationManager.defaultLocale,
      fallbackLocale: TranslationManager.fallbackLocale,
      theme: AppTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () => ArticleLauncher.open(context, article),
              child: const Text('Open'),
            );
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeProviderRepository implements ProviderRepository {
  @override
  Future<List<Country>> getCountries() async {
    return const <Country>[
      Country(
        code: 'VN',
        name: 'Vietnam',
        nativeName: 'Việt Nam',
        defaultLanguageCode: 'vn',
        supportedLanguageCodes: <String>['vn'],
      ),
    ];
  }

  @override
  Future<List<Language>> getLanguages(String countryCode) async {
    return const <Language>[
      Language(code: 'vn', name: 'Vietnamese', nativeName: 'Tiếng Việt'),
    ];
  }

  @override
  Future<NewsProvider?> getProviderById({
    required String countryCode,
    required String languageCode,
    required String providerId,
  }) async {
    for (final provider in _providers) {
      if (provider.id == providerId) return provider;
    }
    return null;
  }

  @override
  Future<List<NewsProvider>> getProviders({
    required String countryCode,
    required String languageCode,
  }) async {
    return _providers;
  }
}

class _ProviderDetailProviderRepository extends _FakeProviderRepository {
  @override
  Future<NewsProvider?> getProviderById({
    required String countryCode,
    required String languageCode,
    required String providerId,
  }) async {
    return _providers.first;
  }
}

class _FakeUserPreferenceRepository implements UserPreferenceRepository {
  String appLocaleCode = TranslationManager.defaultLocaleCode;

  @override
  Future<String> getAppLocaleCode() async {
    return appLocaleCode;
  }

  @override
  Future<UserPreference> getPreference() async {
    return const UserPreference(
      selectedCountryCode: 'VN',
      selectedLanguageCode: 'vn',
      followedProviderIds: <String>['vnexpress', 'thanhnien'],
      isOnboardingCompleted: true,
    );
  }

  @override
  Future<void> reset() async {}

  @override
  Future<void> saveOnboardingPreference({
    required String countryCode,
    required String languageCode,
    required List<String> followedProviderIds,
  }) async {}

  @override
  Future<void> setAppLocaleCode(String localeCode) async {
    appLocaleCode = localeCode;
  }

  @override
  Future<void> setFollowedProviderIds(List<String> providerIds) async {}
}

class _RecordingUserPreferenceRepository implements UserPreferenceRepository {
  String appLocaleCode = TranslationManager.defaultLocaleCode;
  String? savedCountryCode;
  String? savedLanguageCode;

  @override
  Future<String> getAppLocaleCode() async {
    return appLocaleCode;
  }

  @override
  Future<UserPreference> getPreference() async {
    return const UserPreference.empty();
  }

  @override
  Future<void> reset() async {}

  @override
  Future<void> saveOnboardingPreference({
    required String countryCode,
    required String languageCode,
    required List<String> followedProviderIds,
  }) async {
    savedCountryCode = countryCode;
    savedLanguageCode = languageCode;
  }

  @override
  Future<void> setAppLocaleCode(String localeCode) async {
    appLocaleCode = localeCode;
  }

  @override
  Future<void> setFollowedProviderIds(List<String> providerIds) async {}
}

class _FakeNewsRepository implements NewsRepository {
  @override
  Future<void> clearCache() async {}

  @override
  Future<List<Article>> getFeed(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return <Article>[_todayArticle];
  }

  @override
  Future<List<Article>> getLatest(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return <Article>[_todayArticle];
  }

  @override
  Future<List<Article>> getProviderArticles({
    required NewsProvider provider,
    required ProviderCategory category,
    bool forceRefresh = false,
    int? limit,
  }) async {
    return const <Article>[];
  }

  @override
  Future<List<Article>> getTrending(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return <Article>[_trendArticle];
  }
}

class _PagedNewsRepository implements NewsRepository {
  @override
  Future<void> clearCache() async {}

  @override
  Future<List<Article>> getFeed(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return _buildArticles(prefix: 'Today', count: 25);
  }

  @override
  Future<List<Article>> getLatest(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return _buildArticles(prefix: 'Today', count: 25);
  }

  @override
  Future<List<Article>> getProviderArticles({
    required NewsProvider provider,
    required ProviderCategory category,
    bool forceRefresh = false,
    int? limit,
  }) async {
    return const <Article>[];
  }

  @override
  Future<List<Article>> getTrending(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return _buildArticles(prefix: 'Trend', count: 25);
  }
}

class _ProviderDetailNewsRepository implements NewsRepository {
  int? requestedLimit;

  @override
  Future<void> clearCache() async {}

  @override
  Future<List<Article>> getFeed(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return const <Article>[];
  }

  @override
  Future<List<Article>> getLatest(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return const <Article>[];
  }

  @override
  Future<List<Article>> getProviderArticles({
    required NewsProvider provider,
    required ProviderCategory category,
    bool forceRefresh = false,
    int? limit,
  }) async {
    requestedLimit = limit;
    return _buildArticles(prefix: 'Detail', count: 45);
  }

  @override
  Future<List<Article>> getTrending(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return const <Article>[];
  }
}

class _FakeSavedArticleRepository implements SavedArticleRepository {
  final List<SavedArticle> _savedArticles = <SavedArticle>[
    SavedArticle(article: _savedArticle, savedAt: DateTime(2026)),
  ];

  @override
  Future<List<SavedArticle>> getSavedArticles() async {
    return _savedArticles;
  }

  @override
  Future<bool> isSaved(String articleId) async {
    return _savedArticles.any((item) => item.article.id == articleId);
  }

  @override
  Future<void> removeArticle(String articleId) async {
    _savedArticles.removeWhere((item) => item.article.id == articleId);
  }

  @override
  Future<void> saveArticle(Article article) async {
    _savedArticles.add(SavedArticle.fromArticle(article));
  }
}

class _FakeUrlLauncherPlatform extends UrlLauncherPlatform {
  _FakeUrlLauncherPlatform({this.response = true, this.throwOnLaunch = false});

  final bool response;
  final bool throwOnLaunch;
  int launchCount = 0;
  PreferredLaunchMode? requestedMode;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async {
    return response;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchCount += 1;
    requestedMode = options.mode;
    if (throwOnLaunch) {
      throw Exception('Unable to open URL');
    }
    return response;
  }
}

const List<NewsProvider> _providers = <NewsProvider>[
  NewsProvider(
    id: 'vnexpress',
    name: 'VnExpress',
    description: 'Tin nhanh Việt Nam và thế giới.',
    logoUrl: '',
    websiteUrl: 'https://vnexpress.net',
    countryCode: 'VN',
    languageCode: 'vn',
    isRecommended: true,
    categories: <ProviderCategory>[
      ProviderCategory(
        id: 'latest',
        name: 'Latest',
        rssUrl: 'https://vnexpress.net/rss/tin-moi-nhat.rss',
        sortOrder: 0,
      ),
      ProviderCategory(
        id: 'trend',
        name: 'Trend',
        rssUrl: 'https://vnexpress.net/rss/tin-xem-nhieu.rss',
        sortOrder: 1,
      ),
    ],
  ),
  NewsProvider(
    id: 'thanhnien',
    name: 'Thanh Niên',
    description: 'Tin tức 24h, thời sự và đời sống.',
    logoUrl: '',
    websiteUrl: 'https://thanhnien.vn',
    countryCode: 'VN',
    languageCode: 'vn',
    isRecommended: true,
    categories: <ProviderCategory>[
      ProviderCategory(
        id: 'latest',
        name: 'Latest',
        rssUrl: 'https://thanhnien.vn/rss/home.rss',
        sortOrder: 0,
      ),
    ],
  ),
];

final Article _todayArticle = Article(
  id: 'today-article',
  providerId: 'vnexpress',
  providerName: 'VnExpress',
  categoryId: 'latest',
  title: 'Today article',
  description: 'Today article description',
  sourceUrl: 'https://example.com/today',
  publishedAt: DateTime(2026),
  fetchedAt: DateTime(2026),
);

final Article _trendArticle = Article(
  id: 'trend-article',
  providerId: 'thanhnien',
  providerName: 'Thanh Niên',
  categoryId: 'latest',
  title: 'Trend article',
  description: 'Trend article description',
  sourceUrl: 'https://example.com/trend',
  publishedAt: DateTime(2026, 1, 2),
  fetchedAt: DateTime(2026, 1, 2),
);

final Article _savedArticle = Article(
  id: 'saved-article',
  providerId: 'vnexpress',
  providerName: 'VnExpress',
  categoryId: 'latest',
  title: 'Saved article',
  description: 'Saved article description',
  sourceUrl: 'https://example.com/saved',
  publishedAt: DateTime(2026, 1, 3),
  fetchedAt: DateTime(2026, 1, 3),
);

List<Article> _buildArticles({required String prefix, required int count}) {
  return List<Article>.generate(count, (index) {
    final articleNumber = index + 1;
    return Article(
      id: '${prefix.toLowerCase()}-$articleNumber',
      providerId: 'vnexpress',
      providerName: 'VnExpress',
      categoryId: 'latest',
      title: '$prefix article $articleNumber',
      description: '$prefix article $articleNumber description',
      sourceUrl: 'https://example.com/${prefix.toLowerCase()}/$articleNumber',
      publishedAt: DateTime(2026, 1, articleNumber),
      fetchedAt: DateTime(2026, 1, articleNumber),
    );
  });
}

const String _trendRssXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <item>
      <title>Trend article</title>
      <link>https://example.com/trend</link>
      <description>Trend article description</description>
      <pubDate>Mon, 11 May 2026 10:00:00 +0700</pubDate>
    </item>
  </channel>
</rss>
''';

const String _encodedRssXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <item>
      <title><![CDATA[Th&amp;ocirc;ng b&aacute;o thi t&#7889;t nghi&#7879;p]]></title>
      <link>https://example.com/encoded</link>
      <description><![CDATA[<p>C&#7921;u Th&#7911; t&amp;#432;&#7899;ng Th&aacute;i Lan</p>]]></description>
      <pubDate>Mon, 11 May 2026 10:00:00 +0700</pubDate>
    </item>
  </channel>
</rss>
''';
