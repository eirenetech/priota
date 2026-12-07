import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:priota/app/links.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/config.dart';
import 'package:priota/ui/net_image.dart';

Future<void> openLink(String href) async {
  final url = resolveUrl(href);
  if (url == null) return;
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Renders Theta's structured body (`bodyBlocks`: paragraphs, headings,
/// lists, quotes, code, rules and images, with inline marks, links, mentions
/// and custom emoji). Falls back to [fallbackText] when blocks are absent.
class BodyBlocksView extends StatefulWidget {
  const BodyBlocksView({
    super.key,
    required this.blocks,
    this.fallbackText = '',
    this.style,
    this.maxBlocks,
  });

  final List<Json>? blocks;
  final String fallbackText;
  final TextStyle? style;

  /// Show only the first N blocks (for previews).
  final int? maxBlocks;

  @override
  State<BodyBlocksView> createState() => _BodyBlocksViewState();
}

class _BodyBlocksViewState extends State<BodyBlocksView> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final base = widget.style ?? Theme.of(context).textTheme.bodyMedium!;
    var blocks = widget.blocks;
    if (blocks == null || blocks.isEmpty) {
      if (widget.fallbackText.isEmpty) return const SizedBox.shrink();
      return Text(widget.fallbackText, style: base);
    }
    if (widget.maxBlocks != null && blocks.length > widget.maxBlocks!) {
      blocks = blocks.sublist(0, widget.maxBlocks!);
    }
    return _blockColumn(context, blocks, base);
  }

  Widget _blockColumn(BuildContext context, List<Json> blocks, TextStyle base) {
    final children = <Widget>[];
    for (final b in blocks) {
      final w = _block(context, b, base);
      if (w == null) continue;
      if (children.isNotEmpty) children.add(const SizedBox(height: 8));
      children.add(w);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  List<Json> _jsonList(Object? v) =>
      v is List ? v.whereType<Json>().toList() : const [];

  Widget? _block(BuildContext context, Json b, TextStyle base) {
    final scheme = Theme.of(context).colorScheme;
    switch (b['type']) {
      case 'paragraph':
        return Text.rich(
          TextSpan(
            style: base,
            children: _inlines(context, _jsonList(b['content']), base),
          ),
        );
      case 'heading':
        final level = (b['level'] as num?)?.toInt() ?? 2;
        final style = base.copyWith(
          fontWeight: FontWeight.w700,
          fontSize:
              (base.fontSize ?? 14) *
              (level <= 1
                  ? 1.4
                  : level == 2
                  ? 1.25
                  : 1.1),
        );
        return Text.rich(
          TextSpan(
            style: style,
            children: _inlines(context, _jsonList(b['content']), style),
          ),
        );
      case 'list':
        final ordered = b['ordered'] == true;
        final start = (b['start'] as num?)?.toInt() ?? 1;
        final items = b['items'] is List ? (b['items'] as List) : const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(ordered ? '${start + i}.' : '•', style: base),
                    ),
                    Expanded(
                      child: _blockColumn(context, _jsonList(items[i]), base),
                    ),
                  ],
                ),
              ),
          ],
        );
      case 'blockquote':
        return Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: scheme.outlineVariant, width: 3),
            ),
          ),
          child: _blockColumn(
            context,
            _jsonList(b['blocks']),
            base.copyWith(color: scheme.onSurfaceVariant),
          ),
        );
      case 'code':
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              '${b['text'] ?? ''}',
              style: base.copyWith(
                fontFamily: 'monospace',
                fontSize: (base.fontSize ?? 14) * 0.9,
              ),
            ),
          ),
        );
      case 'rule':
        return const Divider();
      case 'image':
        final src = b['src'] as String?;
        final href = b['href'] as String?;
        final img = ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: NetImage(
            src,
            fit: BoxFit.contain,
            semanticLabel: b['alt'] as String?,
          ),
        );
        return href == null
            ? img
            : GestureDetector(onTap: () => openHref(context, href), child: img);
      default:
        return null;
    }
  }

  List<InlineSpan> _inlines(
    BuildContext context,
    List<Json> nodes,
    TextStyle style,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];
    for (final n in nodes) {
      switch (n['type']) {
        case 'text':
          spans.add(TextSpan(text: '${n['text'] ?? ''}'));
        case 'strong':
          spans.add(
            TextSpan(
              style: const TextStyle(fontWeight: FontWeight.w700),
              children: _inlines(context, _jsonList(n['content']), style),
            ),
          );
        case 'em':
          spans.add(
            TextSpan(
              style: const TextStyle(fontStyle: FontStyle.italic),
              children: _inlines(context, _jsonList(n['content']), style),
            ),
          );
        case 'strike':
          spans.add(
            TextSpan(
              style: const TextStyle(decoration: TextDecoration.lineThrough),
              children: _inlines(context, _jsonList(n['content']), style),
            ),
          );
        case 'underline':
          spans.add(
            TextSpan(
              style: const TextStyle(decoration: TextDecoration.underline),
              children: _inlines(context, _jsonList(n['content']), style),
            ),
          );
        case 'code':
          spans.add(
            TextSpan(
              text: '${n['text'] ?? ''}',
              style: TextStyle(
                fontFamily: 'monospace',
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          );
        case 'link':
          final href = '${n['href'] ?? ''}';
          final r = TapGestureRecognizer()
            ..onTap = () => openHref(context, href);
          _recognizers.add(r);
          spans.add(
            TextSpan(
              recognizer: r,
              style: TextStyle(
                color: scheme.primary,
                decoration: TextDecoration.underline,
              ),
              children: _inlines(context, _jsonList(n['content']), style),
            ),
          );
        case 'mention':
          spans.add(
            TextSpan(
              text: '@${n['name'] ?? ''}',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        case 'emoji':
          final url = n['url'] as String?;
          final size = (style.fontSize ?? 14) * 1.3;
          spans.add(
            url == null
                ? TextSpan(text: ':${n['shortcode']}:')
                : WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: NetImage(
                      url,
                      width: size,
                      height: size,
                      fit: BoxFit.contain,
                      semanticLabel: ':${n['shortcode']}:',
                    ),
                  ),
          );
        case 'break':
          spans.add(const TextSpan(text: '\n'));
      }
    }
    return spans;
  }
}
