// Dates, counts, links and the .ics file for events: ports of
// next-app/lib/dates.ts (eventWhen), lib/counts.ts, lib/locationHref.ts,
// lib/routeHref.ts, lib/standalonePages.ts and lib/ics.ts.

import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/config.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/l10n/theta/lib.dart';

String _tag(BuildContext context) => appLocaleOf(context).intlTag;

/// "fredag den 4. december 2026".
String eventFullDate(BuildContext context, DateTime t) =>
    DateFormat.yMMMMEEEEd(_tag(context)).format(t);

/// "17.00": the 24-hour clock.
String eventTime(BuildContext context, DateTime t) =>
    DateFormat.Hm(_tag(context)).format(t);

/// "4. dec. 2026": a short date, as the series line and request rows use.
String eventShortDate(BuildContext context, DateTime t) =>
    DateFormat.yMMMd(_tag(context)).format(t);

/// "4. dec. 2026 17.00".
String eventShortDateTime(BuildContext context, DateTime t) =>
    '${DateFormat.yMMMd(_tag(context)).format(t)} '
    '${DateFormat.Hm(_tag(context)).format(t)}';

/// "december 2026".
String eventMonthYear(BuildContext context, DateTime t) =>
    DateFormat.yMMMM(_tag(context)).format(t);

/// The month's name alone ("december"), for the calendar's heading.
String eventMonthName(BuildContext context, int month) =>
    DateFormat.MMMM(_tag(context)).format(DateTime(2000, month));

/// `eventWhen`: "fredag den 4. december 2026 kl. 17.00 – 19.00", with the
/// end's date written out only when it is another day.
String eventWhen(BuildContext context, DateTime start, DateTime? end) {
  final f = FormatMessages.of(context);
  final from = f.dateAtTime(
    eventFullDate(context, start),
    eventTime(context, start),
  );
  if (end == null) return from;
  final sameDay =
      end.year == start.year &&
      end.month == start.month &&
      end.day == start.day;
  return sameDay
      ? '$from – ${eventTime(context, end)}'
      : '$from – ${f.dateAtTime(eventFullDate(context, end), eventTime(context, end))}';
}

/// "1.234".
String formatCount(BuildContext context, num n) =>
    NumberFormat.decimalPattern(_tag(context)).format(n);

/// "3 deltagere".
String attendeeCountLabel(BuildContext context, int n) {
  final f = FormatMessages.of(context);
  return f.count(formatCount(context, n), f.attendee(n));
}

/// "1 interesseret".
String interestedCountLabel(BuildContext context, int n) {
  final f = FormatMessages.of(context);
  return f.count(formatCount(context, n), f.interested(n));
}

/// "12 medlemmer".
String memberCountLabel(BuildContext context, int n) {
  final f = FormatMessages.of(context);
  return f.count(formatCount(context, n), f.member(n));
}

/// `locationHref`: the organiser's link, or null when it is not one a
/// browser should open (no http(s), or credentials in it).
String? locationHref(String? raw) {
  final url = raw?.trim();
  if (url == null || url.isEmpty) return null;
  final withScheme =
      RegExp(r'^[a-z][a-z0-9+.-]*:(?!\d)', caseSensitive: false).hasMatch(url)
      ? url
      : 'https://$url';
  if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(withScheme)) {
    return null;
  }
  final parsed = Uri.tryParse(withScheme);
  if (parsed == null || parsed.host.isEmpty || parsed.userInfo.isNotEmpty) {
    return null;
  }
  return parsed.toString();
}

/// "Vis rute": OpenStreetMap's directions to the pin.
String routeHref(EventPoint p) =>
    'https://www.openstreetmap.org/directions?to=${p.lat},${p.lng}';

String eventPath(int id) => '/begivenheder/$id';

String eventSignupPagePath(int id) => '/begivenheder/$id/tilmeld';

/// What "Del" shares: with open sign-up, the sign-up page until the event is
/// over; otherwise the event's own page.
String eventSharePath(ThetaEvent e, {DateTime? now}) {
  final over = !(e.endsAt ?? e.startsAt).isAfter(now ?? DateTime.now());
  return e.openSignup && !over ? eventSignupPagePath(e.id) : eventPath(e.id);
}

/// The absolute web address of a Theta path, for sharing and calendars.
String thetaUrl(String path) => '$kThetaUrl$path';

// ---- .ics (lib/ics.ts) ----

const _octetLimit = 75;

String _escapeIcs(String v) => v
    .replaceAll(r'\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll(RegExp(r'\r\n|\r|\n'), r'\n');

String _icsUtc(DateTime t) {
  final u = t.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${u.year.toString().padLeft(4, '0')}${two(u.month)}${two(u.day)}'
      'T${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
}

String _foldLine(String line) {
  final out = <String>[];
  final current = StringBuffer();
  var octets = 0;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = utf8.encode(char).length;
    final limit = out.isEmpty ? _octetLimit : _octetLimit - 1;
    if (octets + size > limit) {
      out.add(current.toString());
      current.clear();
      octets = 0;
    }
    current.write(char);
    octets += size;
  }
  out.add(current.toString());
  return out.join('\r\n ');
}

/// One event as an iCalendar file. [seeEvent] is `lib.icsSeeEvent(url)`,
/// appended to the description. An event with no end lasts an hour.
String buildEventIcs({
  required int id,
  required String title,
  String? description,
  String? location,
  required DateTime startsAt,
  DateTime? endsAt,
  required String url,
  required String seeEvent,
  DateTime? now,
}) {
  final end = endsAt ?? startsAt.add(const Duration(hours: 1));
  final desc = [
    if (description != null && description.trim().isNotEmpty)
      description.trim(),
    seeEvent,
  ].join('\n\n');
  final loc = location?.trim();
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Theta//Begivenheder//DA',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
    'BEGIN:VEVENT',
    'UID:event-$id@theta.dk',
    'DTSTAMP:${_icsUtc(now ?? DateTime.now())}',
    'DTSTART:${_icsUtc(startsAt)}',
    'DTEND:${_icsUtc(end)}',
    'SUMMARY:${_escapeIcs(title)}',
    'DESCRIPTION:${_escapeIcs(desc)}',
    if (loc != null && loc.isNotEmpty) 'LOCATION:${_escapeIcs(loc)}',
    'URL:${_escapeIcs(url)}',
    'END:VEVENT',
    'END:VCALENDAR',
  ];
  return '${lines.map(_foldLine).join('\r\n')}\r\n';
}

/// "faellesspisning-fredag.ics".
String icsFilename(String title, String fallback) {
  var slug = title
      .toLowerCase()
      .replaceAll('æ', 'ae')
      .replaceAll('ø', 'oe')
      .replaceAll('å', 'aa');
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', //
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ñ': 'n', 'ç': 'c', //
  };
  accents.forEach((k, v) => slug = slug.replaceAll(k, v));
  slug = slug
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  if (slug.length > 60) slug = slug.substring(0, 60);
  return '${slug.isEmpty ? fallback : slug}.ics';
}

/// The event's description as plain words, for a calendar entry.
String? eventPlainDescription(ThetaEvent e) {
  final html = e.descriptionHtml;
  if (html == null || html.isEmpty) return e.description;
  return html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>\s*<p[^>]*>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .trim();
}

/// The `.ics` for [e], with the description line in the reader's language.
String eventIcsFor(BuildContext context, ThetaEvent e) {
  final url = thetaUrl(eventPath(e.id));
  return buildEventIcs(
    id: e.id,
    title: e.title,
    description: eventPlainDescription(e),
    location: e.location,
    startsAt: e.startsAt,
    endsAt: e.endsAt,
    url: url,
    seeEvent: LibMessages.of(context).icsSeeEvent(url),
  );
}
