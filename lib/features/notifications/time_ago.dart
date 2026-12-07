import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_time.dart';

/// "nu", "5 min.", "3 t.", "2 d.", then the date (upstream `TimeAgo`).
String timeAgo(BuildContext context, DateTime date, {DateTime? now}) {
  final t = CTimeMessages.of(context);
  final at = now ?? DateTime.now();
  final diff = at.difference(date).inSeconds;
  if (diff < 60) return t.now;
  if (diff < 3600) return t.minutes(diff ~/ 60);
  if (diff < 86400) return t.hours(diff ~/ 3600);
  if (diff < 604800) return t.days(diff ~/ 86400);
  if (diff < 2 * 604800) return t.weeks(1);
  final tag = appLocaleOf(context).intlTag;
  return date.year == at.year
      ? DateFormat.MMMMd(tag).format(date)
      : DateFormat.yMMMMd(tag).format(date);
}

/// [timeAgo] in the small, muted style of a meta line.
class TimeAgo extends StatelessWidget {
  const TimeAgo(this.date, {super.key, this.style});

  final DateTime date;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    timeAgo(context, date),
    style: style ?? Theme.of(context).textTheme.labelSmall,
  );
}
