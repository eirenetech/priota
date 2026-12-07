import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_time.dart';

/// "nu", "5m", "3t", "2d", "1u", then a date: Theta's `TimeAgo`.
String timeAgo(BuildContext context, DateTime t) {
  final m = CTimeMessages.of(context);
  final now = DateTime.now();
  final d = now.difference(t);
  if (d.inMinutes < 1) return m.now;
  if (d.inMinutes < 60) return m.minutes(d.inMinutes);
  if (d.inHours < 24) return m.hours(d.inHours);
  if (d.inDays < 7) return m.days(d.inDays);
  if (d.inDays < 28) return m.weeks(d.inDays ~/ 7);
  final tag = appLocaleOf(context).intlTag;
  return t.year == now.year
      ? DateFormat('d. MMM', tag).format(t)
      : DateFormat('d. MMM y', tag).format(t);
}

/// A full date and time, for tooltips and poll deadlines.
String fullDateTime(BuildContext context, DateTime t) =>
    DateFormat.yMMMd(appLocaleOf(context).intlTag).add_Hm().format(t);

class TimeAgoText extends StatelessWidget {
  const TimeAgoText(this.time, {super.key, this.style});

  final DateTime time;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: fullDateTime(context, time),
    child: Text(timeAgo(context, time), style: style),
  );
}
