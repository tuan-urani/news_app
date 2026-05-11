class Article {
  const Article({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.sourceUrl,
    required this.publishedAt,
    required this.fetchedAt,
    this.imageUrl,
    this.author,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String? ?? '',
      providerId: json['providerId'] as String? ?? '',
      providerName: json['providerName'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      sourceUrl: json['sourceUrl'] as String? ?? '',
      publishedAt:
          DateTime.tryParse(json['publishedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      fetchedAt:
          DateTime.tryParse(json['fetchedAt'] as String? ?? '') ??
          DateTime.now(),
      author: json['author'] as String?,
    );
  }

  final String id;
  final String providerId;
  final String providerName;
  final String categoryId;
  final String title;
  final String description;
  final String? imageUrl;
  final String sourceUrl;
  final DateTime publishedAt;
  final DateTime fetchedAt;
  final String? author;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'providerId': providerId,
    'providerName': providerName,
    'categoryId': categoryId,
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'sourceUrl': sourceUrl,
    'publishedAt': publishedAt.toIso8601String(),
    'fetchedAt': fetchedAt.toIso8601String(),
    'author': author,
  };
}
