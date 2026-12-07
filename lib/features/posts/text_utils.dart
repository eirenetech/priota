/// Plain text of a rendered body, for "Kopiér tekst": block ends become
/// line breaks, tags go, entities are decoded.
String htmlToPlainText(String html) => html
    .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
    .replaceAll(
      RegExp(r'</(p|div|li|h[1-6]|blockquote)>', caseSensitive: false),
      '\n',
    )
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// The mentions in a rendered body (`<a class="mention" data-user-id="7">
/// @Name</a>`, `data-mention-all`), as user id → shown name. The editor
/// uses it to show `@[7]` in `bodyMarkdown` as "@Name".
Map<String, String> mentionNamesFromHtml(String? html) {
  final out = <String, String>{};
  if (html == null) return out;
  final re = RegExp(r'<a\s([^>]*)>([^<]*)</a>', caseSensitive: false);
  for (final m in re.allMatches(html)) {
    final attrs = m.group(1)!;
    if (!RegExp(r'class="[^"]*\bmention\b').hasMatch(attrs)) continue;
    final label = htmlToPlainText(m.group(2)!).replaceFirst(RegExp('^@'), '');
    final id = RegExp(r'data-user-id="(\d+)"').firstMatch(attrs)?.group(1);
    if (id != null) {
      out[id] = label;
    } else if (attrs.contains('data-mention-all')) {
      out['alle'] = label;
    }
  }
  return out;
}
