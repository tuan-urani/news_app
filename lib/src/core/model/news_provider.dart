import 'provider_category.dart';

class NewsProvider {
  const NewsProvider({
    required this.id,
    required this.name,
    required this.description,
    required this.logoUrl,
    required this.websiteUrl,
    required this.countryCode,
    required this.languageCode,
    required this.isRecommended,
    required this.categories,
  });

  factory NewsProvider.fromJson(
    Map<String, dynamic> json, {
    required String countryCode,
    required String languageCode,
  }) {
    final categories =
        (json['categories'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ProviderCategory.fromJson)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return NewsProvider(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      logoUrl: json['logoUrl'] as String? ?? '',
      websiteUrl: json['websiteUrl'] as String? ?? '',
      countryCode: countryCode,
      languageCode: languageCode,
      isRecommended: json['isRecommended'] as bool? ?? false,
      categories: categories,
    );
  }

  final String id;
  final String name;
  final String description;
  final String logoUrl;
  final String websiteUrl;
  final String countryCode;
  final String languageCode;
  final bool isRecommended;
  final List<ProviderCategory> categories;

  ProviderCategory? get latestCategory {
    for (final category in categories) {
      if (category.id == 'latest') return category;
    }
    return categories.isEmpty ? null : categories.first;
  }

  ProviderCategory? get trendCategory {
    for (final category in categories) {
      if (category.id == 'trend') return category;
    }
    return null;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final value = parts.first;
      return value.length <= 2 ? value.toUpperCase() : value.substring(0, 2);
    }
    return parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.substring(0, 1))
        .join()
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'description': description,
    'logoUrl': logoUrl,
    'websiteUrl': websiteUrl,
    'countryCode': countryCode,
    'languageCode': languageCode,
    'isRecommended': isRecommended,
    'categories': categories.map((category) => category.toJson()).toList(),
  };
}
