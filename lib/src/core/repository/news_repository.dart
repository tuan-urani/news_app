import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';

import '../model/article.dart';
import '../model/news_provider.dart';
import '../model/provider_category.dart';

abstract class NewsRepository {
  Future<List<Article>> getFeed(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  });

  Future<List<Article>> getLatest(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  });

  Future<List<Article>> getTrending(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  });

  Future<List<Article>> getProviderArticles({
    required NewsProvider provider,
    required ProviderCategory category,
    bool forceRefresh = false,
    int? limit,
  });

  Future<void> clearCache();
}

class RssNewsRepository implements NewsRepository {
  RssNewsRepository(this._dio, this._preferences);

  static const int _perProviderLimit = 20;
  static final HtmlUnescape _htmlUnescape = HtmlUnescape();
  static const Duration _cacheTtl = Duration(minutes: 15);
  static const String _cachePrefix = 'rss_article_cache_';

  final Dio _dio;
  final SharedPreferences _preferences;

  @override
  Future<List<Article>> getFeed(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) {
    return _getMergedLatest(providers, forceRefresh: forceRefresh);
  }

  @override
  Future<List<Article>> getLatest(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) {
    return _getMergedLatest(providers, forceRefresh: forceRefresh);
  }

  @override
  Future<List<Article>> getTrending(
    List<NewsProvider> providers, {
    bool forceRefresh = false,
  }) async {
    return _getMergedProviderArticles(
      providers,
      forceRefresh: forceRefresh,
      categorySelector: (provider) =>
          provider.trendCategory ?? provider.latestCategory,
    );
  }

  @override
  Future<List<Article>> getProviderArticles({
    required NewsProvider provider,
    required ProviderCategory category,
    bool forceRefresh = false,
    int? limit,
  }) async {
    final cacheKey = _cacheKey(category.rssUrl);
    if (!forceRefresh) {
      final cached = _readCache(cacheKey);
      if (cached != null && !_isCacheExpired(cached.cachedAt)) {
        return cached.articles;
      }
    }

    try {
      final response = await _dio.get<String>(
        category.rssUrl,
        options: Options(
          responseType: ResponseType.plain,
          headers: const <String, String>{
            'User-Agent': 'Mozilla/5.0 NewsApp/1.0',
            'Accept': 'application/rss+xml, application/xml, text/xml, */*',
          },
        ),
      );
      final rawXml = response.data;
      if (rawXml == null || rawXml.isEmpty) return const <Article>[];

      final document = XmlDocument.parse(rawXml);
      final items = document.findAllElements('item').toList();
      final entries = items.isEmpty
          ? document.findAllElements('entry').toList()
          : items;
      final fetchedAt = DateTime.now();
      final itemLimit = limit ?? _perProviderLimit;

      final articles = entries
          .take(itemLimit)
          .map(
            (item) => _mapXmlItem(
              item: item,
              provider: provider,
              category: category,
              fetchedAt: fetchedAt,
            ),
          )
          .where(
            (article) =>
                article.title.isNotEmpty && article.sourceUrl.isNotEmpty,
          )
          .toList(growable: false);
      await _writeCache(cacheKey, articles);
      return articles;
    } catch (_) {
      final cached = _readCache(cacheKey);
      if (cached != null) return cached.articles;
      return const <Article>[];
    }
  }

  @override
  Future<void> clearCache() async {
    final keys = _preferences
        .getKeys()
        .where((key) => key.startsWith(_cachePrefix))
        .toList(growable: false);
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }

  Future<List<Article>> _getMergedLatest(
    List<NewsProvider> providers, {
    required bool forceRefresh,
  }) async {
    return _getMergedProviderArticles(
      providers,
      forceRefresh: forceRefresh,
      categorySelector: (provider) => provider.latestCategory,
    );
  }

  Future<List<Article>> _getMergedProviderArticles(
    List<NewsProvider> providers, {
    required bool forceRefresh,
    required ProviderCategory? Function(NewsProvider provider) categorySelector,
  }) async {
    final articleGroups = await Future.wait(
      providers.map((provider) async {
        final category = categorySelector(provider);
        if (category == null) return const <Article>[];
        return getProviderArticles(
          provider: provider,
          category: category,
          forceRefresh: forceRefresh,
        );
      }),
    );

    final deduped = <String, Article>{};
    for (final articles in articleGroups) {
      for (final article in articles) {
        deduped.putIfAbsent(_dedupeKey(article), () => article);
      }
    }

    final merged = deduped.values.toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return merged;
  }

  Article _mapXmlItem({
    required XmlElement item,
    required NewsProvider provider,
    required ProviderCategory category,
    required DateTime fetchedAt,
  }) {
    final title = _childText(item, 'title');
    final descriptionRaw =
        _childText(item, 'description') ??
        _childText(item, 'summary') ??
        _childText(item, 'content');
    final sourceUrl = _sourceUrl(item);
    final imageUrl = _imageUrl(item, descriptionRaw);
    final publishedText =
        _childText(item, 'pubDate') ??
        _childText(item, 'published') ??
        _childText(item, 'updated');
    final publishedAt = _parseDate(publishedText) ?? fetchedAt;

    return Article(
      id: sourceUrl,
      providerId: provider.id,
      providerName: provider.name,
      categoryId: category.id,
      title: _cleanText(title),
      description: _cleanHtml(descriptionRaw),
      imageUrl: imageUrl,
      sourceUrl: sourceUrl,
      publishedAt: publishedAt,
      fetchedAt: fetchedAt,
      author: _childText(item, 'creator') ?? _childText(item, 'author'),
    );
  }

  String _sourceUrl(XmlElement item) {
    final link = _childElement(item, 'link');
    if (link == null) return '';
    final href = link.getAttribute('href');
    return _cleanText(href ?? link.innerText);
  }

  String? _imageUrl(XmlElement item, String? descriptionRaw) {
    for (final child in item.childElements) {
      final localName = child.name.local;
      if (localName == 'enclosure' ||
          localName == 'content' ||
          localName == 'thumbnail') {
        final url = child.getAttribute('url');
        if (url != null && url.isNotEmpty) return url;
      }
    }

    if (descriptionRaw == null) return null;
    final match = RegExp(
      '<img[^>]+src=[\'"]([^\'"]+)[\'"]',
      caseSensitive: false,
    ).firstMatch(descriptionRaw);
    return match?.group(1);
  }

  XmlElement? _childElement(XmlElement item, String localName) {
    for (final child in item.childElements) {
      if (child.name.local == localName) return child;
    }
    return null;
  }

  String? _childText(XmlElement item, String localName) {
    final child = _childElement(item, localName);
    final text = child?.innerText.trim();
    return text == null || text.isEmpty ? null : text;
  }

  String _cleanHtml(String? value) {
    if (value == null) return '';
    final withoutImages = value.replaceAll(
      RegExp('<img[^>]*>', caseSensitive: false),
      ' ',
    );
    final withoutTags = withoutImages.replaceAll(RegExp('<[^>]+>'), ' ');
    return _cleanText(withoutTags);
  }

  String _cleanText(String? value) {
    if (value == null) return '';
    return _decodeHtmlEntities(value).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _decodeHtmlEntities(String value) {
    var decoded = value;
    for (var index = 0; index < 3; index++) {
      final next = _htmlUnescape.convert(decoded);
      if (next == decoded) return next;
      decoded = next;
    }
    return decoded;
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = _normalizeDate(value.trim());
    final iso = DateTime.tryParse(normalized);
    if (iso != null) return iso;

    final formats = <String>[
      'EEE, dd MMM yyyy HH:mm:ss Z',
      'EEE, dd MMM yy HH:mm:ss Z',
      'dd MMM yyyy HH:mm:ss Z',
      'yyyy-MM-dd HH:mm:ss',
    ];

    for (final pattern in formats) {
      try {
        return DateFormat(pattern, 'en_US').parseLoose(normalized);
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  String _normalizeDate(String value) {
    return value.replaceAllMapped(RegExp(r'GMT([+-])(\d{1,2})'), (match) {
      final sign = match.group(1) ?? '+';
      final hour = (match.group(2) ?? '0').padLeft(2, '0');
      return '$sign${hour}00';
    });
  }

  String _dedupeKey(Article article) {
    if (article.sourceUrl.isNotEmpty) return article.sourceUrl;
    return article.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _cacheKey(String rssUrl) {
    return '$_cachePrefix${base64Url.encode(utf8.encode(rssUrl))}';
  }

  _CachedArticles? _readCache(String key) {
    final rawJson = _preferences.getString(key);
    if (rawJson == null || rawJson.isEmpty) return null;

    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final cachedAt =
          DateTime.tryParse(decoded['cachedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final articles = (decoded['articles'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(Article.fromJson)
          .toList(growable: false);
      return _CachedArticles(cachedAt: cachedAt, articles: articles);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCache(String key, List<Article> articles) async {
    final rawJson = jsonEncode(<String, dynamic>{
      'cachedAt': DateTime.now().toIso8601String(),
      'articles': articles.map((article) => article.toJson()).toList(),
    });
    await _preferences.setString(key, rawJson);
  }

  bool _isCacheExpired(DateTime cachedAt) {
    return DateTime.now().difference(cachedAt) > _cacheTtl;
  }
}

class _CachedArticles {
  const _CachedArticles({required this.cachedAt, required this.articles});

  final DateTime cachedAt;
  final List<Article> articles;
}
