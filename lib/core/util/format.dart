import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_time.dart';

/// "nu", "5m", "3t", "2d", "3u", then the date ("4. dec." / "4. dec. 2025"),
/// in the active language (Theta's `cTime` words).
String relativeTime(DateTime t) {
  final m = CTimeMessages.forLocale(activeLocale);
  final now = DateTime.now();
  final d = now.difference(t);
  if (d.inMinutes < 1) return m.now;
  if (d.inMinutes < 60) return m.minutes(d.inMinutes);
  if (d.inHours < 24) return m.hours(d.inHours);
  if (d.inDays < 7) return m.days(d.inDays);
  if (d.inDays < 28) return m.weeks(d.inDays ~/ 7);
  final tag = activeLocale.intlTag;
  if (t.year == now.year) return DateFormat('d. MMM', tag).format(t);
  return DateFormat('d. MMM y', tag).format(t);
}

/// "tirsdag 9. dec. kl. 19.00" in the active language.
String formatEventTime(DateTime t) =>
    DateFormat("EEEE d. MMM 'kl.' HH.mm", activeLocale.intlTag).format(t);

/// Strips tags from the small server-rendered HTML snippets (poll options).
String stripHtml(String html) => html
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .trim();
