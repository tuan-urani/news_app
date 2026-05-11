import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/locale/locale_key.dart';
import 'package:news/src/ui/home/bloc/home_bloc.dart';
import 'package:news/src/ui/home/components/home_body.dart';
import 'package:news/src/ui/home/components/home_drawer.dart';
import 'package:news/src/ui/home/components/home_navigation_header.dart';
import 'package:news/src/utils/article_launcher.dart';
import 'package:news/src/utils/article_sharer.dart';
import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_pages.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = Get.find<HomeBloc>()..load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>.value(
      value: _bloc,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final showAddSourceButton =
              state.selectedTab == HomeTab.site &&
              !state.isShowingSavedArticles;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: HomeNavigationHeader(
              selectedTab: state.selectedTab,
              isShowingSavedArticles: state.isShowingSavedArticles,
              onTabSelected: _bloc.selectTab,
              onSavedBackTap: _bloc.hideSavedArticles,
              onSettingsTap: _openSettings,
            ),
            drawer: HomeDrawer(
              onFavoriteArticles: _bloc.showSavedArticles,
              onAddSources: _openManageSources,
              onSettings: _openSettings,
            ),
            body: HomeBody(
              state: state,
              onRefresh: _bloc.refreshCurrentTab,
              onAddSources: _openManageSources,
              onOpenArticle: _openArticle,
              onBookmarkTap: _bloc.toggleBookmark,
              onShareArticle: _shareArticle,
              onProviderTap: _openProvider,
              onLoadMore: _bloc.loadMoreCurrentTab,
            ),
            floatingActionButton: showAddSourceButton
                ? FloatingActionButton(
                    tooltip: LocaleKey.homeAddSources.tr,
                    onPressed: _openManageSources,
                    child: const Icon(Icons.add_circle_outline_rounded),
                  )
                : null,
          );
        },
      ),
    );
  }

  Future<void> _openManageSources() async {
    await Get.toNamed(AppPages.manageSources);
    await _bloc.load();
  }

  Future<void> _openSettings() async {
    await Get.toNamed(AppPages.settings);
    await _bloc.load();
  }

  Future<void> _openProvider(String providerId) async {
    await Get.toNamed(
      AppPages.providerDetail,
      arguments: <String, String>{'providerId': providerId},
    );
    await _bloc.load();
  }

  Future<void> _openArticle(Article article) async {
    await ArticleLauncher.open(context, article);
  }

  Future<void> _shareArticle(Article article) async {
    await ArticleSharer.share(context, article);
  }
}
