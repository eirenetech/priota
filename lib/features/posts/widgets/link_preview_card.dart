import 'package:flutter/material.dart';

import 'package:priota/app/links.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/l10n/theta/c_link_preview.dart';
import 'package:priota/ui/net_image.dart';

/// The first link in a rendered body that is not a mention: the one a
/// preview card is drawn for (Theta's `BodyLinkPreview`).
String? firstLinkInHtml(String? html) {
  if (html == null) return null;
  for (final m in RegExp(
    r'<a\s([^>]*)>',
    caseSensitive: false,
  ).allMatches(html)) {
    final attrs = m.group(1)!;
    if (RegExp(r'class="[^"]*\bmention\b').hasMatch(attrs)) continue;
    final href = RegExp(r'href="([^"]+)"').firstMatch(attrs)?.group(1);
    if (href != null && RegExp(r'^https?://').hasMatch(href)) {
      return href.replaceAll('&amp;', '&');
    }
  }
  return null;
}

/// The first `http(s)://` URL in typed text (Theta's `findFirstUrl`):
/// trailing punctuation and unbalanced brackets trimmed, a dotted host.
String? findFirstUrl(String text) {
  for (final m in RegExp(r'https?://[^\s<>]+').allMatches(text)) {
    var url = m.group(0)!;
    url = url.replaceFirst(RegExp(r'''[.,;:!?'"]+$'''), '');
    while (url.endsWith(')') &&
        '('.allMatches(url).length < ')'.allMatches(url).length) {
      url = url.substring(0, url.length - 1);
    }
    while (url.endsWith(']') &&
        '['.allMatches(url).length < ']'.allMatches(url).length) {
      url = url.substring(0, url.length - 1);
    }
    final host = Uri.tryParse(url)?.host ?? '';
    if (host.contains('.')) return url;
  }
  return null;
}

/// Same target, spelled differently (scheme, `www.`, trailing slash).
bool sameLinkTarget(String a, String b) {
  String norm(String s) => s
      .trim()
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'^www\.'), '')
      .replaceFirst(RegExp(r'/+$'), '')
      .toLowerCase();
  return norm(a) == norm(b);
}

final _previewCache = <String, Future<LinkPreviewData?>>{};

/// A preview card for [url], or nothing when the server has none.
/// [onDismiss] adds the composer's ✕.
class LinkPreviewCard extends StatefulWidget {
  const LinkPreviewCard({super.key, required this.url, this.onDismiss});

  final String url;
  final VoidCallback? onDismiss;

  @override
  State<LinkPreviewCard> createState() => _LinkPreviewCardState();
}

class _LinkPreviewCardState extends State<LinkPreviewCard> {
  late Future<LinkPreviewData?> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future = _load(widget.url);
  }

  @override
  void didUpdateWidget(LinkPreviewCard old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _future = _load(widget.url);
  }

  Future<LinkPreviewData?> _load(String url) {
    final api = AppScope.api(context);
    return _previewCache.putIfAbsent(
      url,
      () => api.linkPreview(url).catchError((Object e) {
        _previewCache.remove(url);
        if (e is ApiException) return null;
        throw e;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LinkPreviewData?>(
      future: _future,
      builder: (context, snap) {
        final p = snap.data;
        if (p == null || !LinkPreviewData.drawable.contains(p.kind)) {
          return const SizedBox.shrink();
        }
        return _card(context, p);
      },
    );
  }

  Widget _card(BuildContext context, LinkPreviewData p) {
    final m = CLinkPreviewMessages.of(context);
    final theme = Theme.of(context);
    final kindLabel = switch (p.kind) {
      'group' => m.group,
      'invite' => m.invitation,
      'document' => m.document,
      'profile' => m.profile,
      'event' => m.event,
      'post' => m.post,
      _ => p.siteName ?? Uri.tryParse(p.url)?.host ?? '',
    };
    return Card(
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openHref(context, p.url.isEmpty ? widget.url : p.url),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (p.imageUrl != null)
              SizedBox(
                width: 96,
                height: 96,
                child: NetImage(p.imageUrl, semanticLabel: p.title),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (kindLabel.isNotEmpty)
                      Text(kindLabel, style: theme.textTheme.labelSmall),
                    if (p.title != null)
                      Text(
                        p.title!,
                        style: theme.textTheme.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (p.description != null)
                      Text(
                        p.description!,
                        style: theme.textTheme.bodySmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
            if (widget.onDismiss != null)
              IconButton(
                tooltip: m.removePreview,
                icon: const Icon(Icons.close, size: 18),
                onPressed: widget.onDismiss,
              ),
          ],
        ),
      ),
    );
  }
}
