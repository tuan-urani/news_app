import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/article.dart';
import '../model/saved_article.dart';

abstract class SavedArticleRepository {
  Future<List<SavedArticle>> getSavedArticles();

  Future<void> saveArticle(Article article);

  Future<void> removeArticle(String articleId);

  Future<bool> isSaved(String articleId);
}

class SharedPreferencesSavedArticleRepository
    implements SavedArticleRepository {
  SharedPreferencesSavedArticleRepository(this._preferences);

  static const String _savedArticlesKey = 'saved_articles';

  final SharedPreferences _preferences;

  @override
  Future<List<SavedArticle>> getSavedArticles() async {
    final rawJson = _preferences.getString(_savedArticlesKey);
    if (rawJson == null || rawJson.isEmpty) return const <SavedArticle>[];

    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(SavedArticle.fromJson)
        .toList(growable: false)
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  @override
  Future<void> saveArticle(Article article) async {
    final articles = await getSavedArticles();
    final deduped = <SavedArticle>[
      SavedArticle.fromArticle(article),
      ...articles.where((item) => item.article.id != article.id),
    ];
    await _save(deduped);
  }

  @override
  Future<void> removeArticle(String articleId) async {
    final articles = await getSavedArticles();
    await _save(
      articles.where((item) => item.article.id != articleId).toList(),
    );
  }

  @override
  Future<bool> isSaved(String articleId) async {
    final articles = await getSavedArticles();
    return articles.any((item) => item.article.id == articleId);
  }

  Future<void> _save(List<SavedArticle> articles) async {
    final rawJson = jsonEncode(
      articles.map((article) => article.toJson()).toList(),
    );
    await _preferences.setString(_savedArticlesKey, rawJson);
  }
}
