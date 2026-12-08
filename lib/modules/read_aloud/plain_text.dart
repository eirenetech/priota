// What read-aloud reads: the plain text of a post or comment, from its
// `bodyBlocks` (the structured body lib/ui/rich_content.dart renders), else
// its rendered HTML, else the excerpt.

import 'package:priota/core/api/models.dart';
import 'package:priota/features/posts/text_utils.dart' show htmlToPlainText;

/// The plain text of `bodyBlocks`: one block per line (a blank line between
/// paragraphs, so the voice pauses), list items on their own lines, images
/// by their alt text.
String blocksToPlainText(List<Json> blocks) {
  final out = <String>[];
  for (final b in blocks) {
    final t = _block(b).trim();
    if (t.isNotEmpty) out.add(t);
  }
  return out.join('\n\n');
}

String _block(Json b) => switch (b['type']) {
  'paragraph' || 'heading' => _inlines(b['content']),
  'list' => [
    for (final item in _list(b['items']))
      blocksToPlainText(_jsonList(item)).replaceAll('\n\n', '\n'),
  ].where((s) => s.isNotEmpty).join('\n'),
  'blockquote' => blocksToPlainText(_jsonList(b['blocks'])),
  'code' => '${b['text'] ?? ''}',
  'image' => '${b['alt'] ?? ''}',
  _ => '',
};

String _inlines(Object? nodes) {
  final s = StringBuffer();
  for (final n in _jsonList(nodes)) {
    switch (n['type']) {
      case 'text' || 'code':
        s.write(n['text'] ?? '');
      case 'strong' || 'em' || 'strike' || 'underline' || 'link':
        s.write(_inlines(n['content']));
      case 'mention':
        s.write(n['name'] ?? '');
      case 'break':
        s.write('\n');
      // Custom emoji (`:shortcode:`) are not read.
    }
  }
  return s.toString();
}

List<Object?> _list(Object? v) => v is List ? v : const [];

List<Json> _jsonList(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const [];

/// A post's title and body, as read aloud.
String postSpeechText(PostCard post) {
  final title = post.title?.trim() ?? '';
  final blocks = post.bodyBlocks;
  final html = post.raw['bodyHtml'];
  final body = blocks != null && blocks.isNotEmpty
      ? blocksToPlainText(blocks)
      : html is String && html.isNotEmpty
      ? htmlToPlainText(html)
      : post.excerpt.trim();
  return [title, body].where((s) => s.isNotEmpty).join('\n\n');
}

/// A comment's body, as read aloud; empty for a removed comment.
String commentSpeechText(Comment comment) {
  if (comment.isRemoved) return '';
  final blocks = comment.bodyBlocks;
  if (blocks != null && blocks.isNotEmpty) return blocksToPlainText(blocks);
  return htmlToPlainText(comment.bodyHtml);
}
