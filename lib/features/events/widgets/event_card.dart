import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/event_bits.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/theme/skin_widgets.dart';

/// One event in a list (`EventCard`): cover with its date and badges, when,
/// title, place, who is coming, the discussion's size and its groups.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    this.moreDates = false,
    this.distance,
  });

  final ThetaEvent event;

  /// How far it is from the reader's area ("ca. 25 km"), after the place.
  final String? distance;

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

    final place = placeLine(e.location, distance);
    if (!context.skin.isClassic) {
      return _SkinEventRow(event: e, line: countLine, place: place);
    }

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
                  if (place != null)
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
                              place,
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

/// An event in the studio skins (the prototype's `EventTile`): its own
/// panel with the date chip, the title, when and where, who is coming, and
/// the cover as a small picture at the end.
class _SkinEventRow extends StatelessWidget {
  const _SkinEventRow({
    required this.event,
    required this.line,
    required this.place,
  });

  final ThetaEvent event;
  final String line;
  final String? place;

  @override
  Widget build(BuildContext context) {
    final e = event;
    final t = CEventsMessages.of(context);
    final p = context.skinPalette;
    final narrow = MediaQuery.sizeOf(context).width < 520;
    final muted = TextStyle(color: p.muted, fontSize: 12.5, height: 1.35);
    return SkinPanel(
      fold: false,
      child: InkWell(
        onTap: () => context.push(eventPath(e.id), extra: e),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkinDateChip(
                day: '${e.startsAt.day}',
                // JavaScript's month, 0-11, as upstream passes it.
                month: t.monthShort(e.startsAt.month - 1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      eventWhen(context, e.startsAt, e.endsAt),
                      style: muted,
                    ),
                    if (place != null)
                      Text(
                        place!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (e.goingAvatars.isNotEmpty)
                          AvatarRow(
                            users: e.goingAvatars,
                            max: EventCard.maxGoingAvatars,
                            size: 20,
                          ),
                        Text(line, style: muted),
                        if (e.isPubliclyVisible) const EventPublicBadge(),
                        if (e.inviteOnly) const EventInviteOnlyBadge(),
                      ],
                    ),
                  ],
                ),
              ),
              if (e.coverUrl != null && !narrow) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    context.skin.isPaper ? 3 : 12,
                  ),
                  child: SizedBox(
                    width: 120,
                    child: EventCover(url: e.coverUrl, aspectRatio: 1.5),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 14, left: 4),
                child: Icon(Icons.chevron_right, size: 19, color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Byens værksted · ca. 25 km": the place and the distance, either alone,
/// or null when there is neither.
String? placeLine(String? location, String? distance) {
  final parts = [
    if (location != null && location.trim().isNotEmpty) location.trim(),
    ?distance,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
