import 'article.dart';

class SavedArticle {
  const SavedArticle({required this.article, required this.savedAt});

  factory SavedArticle.fromJson(Map<String, dynamic> json) {
    return SavedArticle(
      article: Article.fromJson(
        json['article'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      savedAt:
          DateTime.tryParse(json['savedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  factory SavedArticle.fromArticle(Article article) {
    return SavedArticle(article: article, savedAt: DateTime.now());
  }

  final Article article;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'article': article.toJson(),
    'savedAt': savedAt.toIso8601String(),
  };
}
