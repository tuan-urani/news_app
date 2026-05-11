class ProviderCategory {
  const ProviderCategory({
    required this.id,
    required this.name,
    required this.rssUrl,
    required this.sortOrder,
  });

  factory ProviderCategory.fromJson(Map<String, dynamic> json) {
    return ProviderCategory(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      rssUrl: json['rssUrl'] as String? ?? '',
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }

  final String id;
  final String name;
  final String rssUrl;
  final int sortOrder;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'rssUrl': rssUrl,
    'sortOrder': sortOrder,
  };
}
