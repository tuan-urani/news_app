import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import 'package:news/src/core/model/article.dart';
import 'package:news/src/locale/locale_key.dart';

class ArticleSharer {
  ArticleSharer._();

  static Future<void> share(BuildContext context, Article article) async {
    final text = _shareText(article);
    if (text.isEmpty) {
      _showShareError(context);
      return;
    }

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: article.title.trim().isEmpty ? null : article.title.trim(),
          sharePositionOrigin: _shareOrigin(context),
        ),
      );
    } on Exception {
      if (!context.mounted) return;
      _showShareError(context);
    }
  }

  static String _shareText(Article article) {
    final parts = <String>[
      article.title.trim(),
      article.sourceUrl.trim(),
    ].where((part) => part.isNotEmpty);
    return parts.join('\n');
  }

  static Rect? _shareOrigin(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final position = renderObject.localToGlobal(Offset.zero);
    return position & renderObject.size;
  }

  static void _showShareError(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(LocaleKey.articleShareError.tr)));
  }
}
