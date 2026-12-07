import 'package:flutter/material.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/event_attendance.dart';
import 'package:priota/ui/net_image.dart';

/// "OFFENTLIG": the event opens for anyone (`isPubliclyVisible`, never
/// `!isPrivate`, which is only half the rule).
class EventPublicBadge extends StatelessWidget {
  const EventPublicBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Pill(
      text: CEventsMessages.of(context).public.toUpperCase(),
      background: scheme.tertiaryContainer,
      foreground: scheme.onTertiaryContainer,
    );
  }
}

/// "Efter invitation".
class EventInviteOnlyBadge extends StatelessWidget {
  const EventInviteOnlyBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Pill(
      icon: Icons.lock_outline,
      text: EventAttendanceMessages.of(context).inviteOnly,
      background: scheme.secondaryContainer,
      foreground: scheme.onSecondaryContainer,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// The cover at 2:1, or the plain colour of an event without one.
class EventCover extends StatelessWidget {
  const EventCover({super.key, required this.url, this.aspectRatio = 2});

  final String? url;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: url == null
          ? ColoredBox(color: Theme.of(context).colorScheme.primaryContainer)
          : NetImage(url),
    );
  }
}

/// The month over the day, as on a paper calendar.
class EventDateBadge extends StatelessWidget {
  const EventDateBadge({super.key, required this.date, this.large = false});

  final DateTime date;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = CEventsMessages.of(context);
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              // JavaScript's month, 0-11, as upstream passes it.
              t.monthShort(date.month - 1).toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${date.day}',
              style:
                  (large
                          ? theme.textTheme.headlineSmall
                          : theme.textTheme.titleMedium)
                      ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

/// Overlapping faces, at most [max] of them.
class AvatarRow extends StatelessWidget {
  const AvatarRow({
    super.key,
    required this.users,
    this.max = 5,
    this.size = 28,
    this.onTap,
  });

  final List<UserSummary> users;
  final int max;
  final double size;
  final void Function(UserSummary user)? onTap;

  @override
  Widget build(BuildContext context) {
    final shown = users.take(max).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    final step = size * 0.75;
    return SizedBox(
      height: size + 4,
      width: step * (shown.length - 1) + size + 4,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * step,
              child: Tooltip(
                message: shown[i].displayName,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onTap == null ? null : () => onTap!(shown[i]),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      shape: BoxShape.circle,
                    ),
                    child: UserAvatar(
                      avatar: shown[i].avatar,
                      name: shown[i].name,
                      size: size,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// An icon and a line of text, as the event page lists time, place, seats.
class EventInfoLine extends StatelessWidget {
  const EventInfoLine({super.key, required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: muted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DefaultTextStyle.merge(
              style: TextStyle(color: muted),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// The event's own "Gentages hver uge til …" line.
String? seriesLine(
  BuildContext context,
  ThetaEvent e,
  String Function(DateTime) date,
) {
  final s = e.series;
  if (s == null) return null;
  return CEventsMessages.of(context).seriesRepeats(
    s.repeat,
    s.lastStartsAt == null ? '' : date(s.lastStartsAt!),
  );
}
