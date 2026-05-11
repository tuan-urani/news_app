import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/locale/locale_key.dart';

class ArticleLauncher {
  ArticleLauncher._();

  static Future<void> open(BuildContext context, Article article) async {
    final uri = Uri.tryParse(article.sourceUrl);
    if (uri == null || !_isWebUrl(uri)) {
      _showOpenError(context);
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (launched) return;
      // On iOS, SFSafariViewController can report `false` when the user
      // dismisses the browser before the plugin receives its load-complete
      // callback. The article has already been opened in that case.
      return;
    } on Exception {
      // Show the same localized failure message for invalid platform/browser
      // handoff errors.
    }

    if (!context.mounted) return;
    _showOpenError(context);
  }

  static bool _isWebUrl(Uri uri) {
    return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  static void _showOpenError(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(LocaleKey.articleOpenError.tr)));
  }
}
