import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/event_bits.dart';
import 'package:priota/l10n/theta/c_events.dart';

/// One event in a list (`EventCard`): cover with its date and badges, when,
/// title, place, who is coming, the discussion's size and its groups.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, this.moreDates = false});

  final ThetaEvent event;

  /// A list that shows a series by its next date says how many follow.
  final bool moreDates;

  /// The wire sends twelve faces; five fit the narrowest card.
  static const maxGoingAvatars = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = CEventsMessages.of(context);
    final e = event;
    final s = e.rsvpSummary;
    final counts = <String>[
      if (s.goingCount > 0) attendeeCountLabel(context, s.goingCount),
      if (s.interestedCount > 0)
        interestedCountLabel(context, s.interestedCount),
    ];
    final countLine = [
      counts.isEmpty ? t.noSignUpsYet : counts.join(' · '),
      if (e.postCount > 0) t.posts(e.postCount),
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push(eventPath(e.id), extra: e),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                EventCover(url: e.coverUrl, aspectRatio: 2.4),
                Positioned(
                  top: 10,
                  left: 10,
                  child: EventDateBadge(date: e.startsAt),
                ),
                if (e.isPubliclyVisible || e.inviteOnly)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (e.isPubliclyVisible) const EventPublicBadge(),
                        if (e.isPubliclyVisible && e.inviteOnly)
                          const SizedBox(height: 4),
                        if (e.inviteOnly) const EventInviteOnlyBadge(),
                      ],
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eventWhen(context, e.startsAt, e.endsAt).toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (moreDates && (e.series?.laterCount ?? 0) > 0)
                    Text(
                      t.moreDates(e.series!.laterCount),
                      style: theme.textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                  Semantics(
                    header: true,
                    child: Text(
                      e.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (e.location != null && e.location!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              e.location!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (e.goingAvatars.isNotEmpty)
                        AvatarRow(
                          users: e.goingAvatars,
                          max: maxGoingAvatars,
                          size: 24,
                        ),
                      Text(countLine, style: theme.textTheme.bodySmall),
                    ],
                  ),
                  if (e.groups.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final g in e.groups)
                          Chip(
                            label: Text(g.name),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
