import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_time.dart';

/// "nu", "5m", "3t", "2d", "1u", then a date: an inbox row's time, as
/// upstream's `TimeAgo`.
String timeAgo(BuildContext context, DateTime t, {DateTime? now}) {
  final m = CTimeMessages.of(context);
  final at = now ?? DateTime.now();
  final d = at.difference(t);
  if (d.inMinutes < 1) return m.now;
  if (d.inMinutes < 60) return m.minutes(d.inMinutes);
  if (d.inHours < 24) return m.hours(d.inHours);
  if (d.inDays < 7) return m.days(d.inDays);
  if (d.inDays < 35) return m.weeks(d.inDays ~/ 7);
  final tag = appLocaleOf(context).intlTag;
  return t.year == at.year
      ? DateFormat('d. MMM', tag).format(t)
      : DateFormat('d. MMM y', tag).format(t);
}

/// "14.02" today, "3. dec. 14.02" before: when a message was sent.
String sentTime(BuildContext context, DateTime t, {DateTime? now}) {
  final at = now ?? DateTime.now();
  final tag = appLocaleOf(context).intlTag;
  final sameDay = t.year == at.year && t.month == at.month && t.day == at.day;
  final time = DateFormat('HH.mm', tag).format(t);
  if (sameDay) return time;
  final date = t.year == at.year
      ? DateFormat('d. MMM', tag).format(t)
      : DateFormat('d. MMM y', tag).format(t);
  return '$date $time';
}
