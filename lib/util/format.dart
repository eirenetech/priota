import 'package:intl/intl.dart';

/// "nu", "5 min", "3 t", "2 d", "4. dec.", "4. dec. 2025".
String relativeTime(DateTime t) {
  final now = DateTime.now();
  final d = now.difference(t);
  if (d.inMinutes < 1) return 'nu';
  if (d.inMinutes < 60) return '${d.inMinutes} min';
  if (d.inHours < 24) return '${d.inHours} t';
  if (d.inDays < 7) return '${d.inDays} d';
  if (t.year == now.year) return DateFormat('d. MMM', 'da').format(t);
  return DateFormat('d. MMM y', 'da').format(t);
}

/// "tirsdag 9. dec. kl. 19.00".
String eventTime(DateTime t) =>
    DateFormat("EEEE d. MMM 'kl.' HH.mm", 'da').format(t);

/// Strips tags from the small server-rendered HTML snippets (poll options).
String stripHtml(String html) => html
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .trim();

String plural(int n, String one, String many) => '$n ${n == 1 ? one : many}';
