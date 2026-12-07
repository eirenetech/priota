import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/event_organizers.dart';
import 'package:priota/ui/net_image.dart';

/// Who organizes an event, as data: the organizing group alone, or else the
/// creator and the co-editors.
class EventOrganizer {
  const EventOrganizer({
    required this.name,
    this.href,
    this.imageUrl,
    this.avatar,
  });

  final String name;
  final String? href;
  final String? imageUrl;
  final Avatar? avatar;
}

List<EventOrganizer> eventOrganizers(ThetaEvent e) {
  final host = e.hostGroup;
  if (host != null) {
    return [
      EventOrganizer(
        name: host.name,
        href: '/grupper/${host.slug}',
        imageUrl: host.imageUrl,
      ),
    ];
  }
  // `createdBy` is null when the account is gone: nobody to name or link.
  return [
    for (final u in [?e.createdBy, ...e.editors])
      EventOrganizer(
        name: u.name ?? '',
        href: '/profil/${u.id}',
        avatar: u.avatar,
      ),
  ];
}

/// "Arrangeret af" with faces and names (`EventOrganizers`).
class EventOrganizersView extends StatelessWidget {
  const EventOrganizersView({super.key, required this.event});

  final ThetaEvent event;

  @override
  Widget build(BuildContext context) {
    final people = eventOrganizers(event);
    if (people.isEmpty) return const SizedBox.shrink();
    final t = EventOrganizersMessages.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in people.take(5))
                  Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: p.avatar != null
                        ? UserAvatar(avatar: p.avatar, name: p.name, size: 28)
                        : ClipOval(
                            child: SizedBox.square(
                              dimension: 28,
                              child: p.imageUrl == null
                                  ? ColoredBox(
                                      color: theme.colorScheme.primaryContainer,
                                      child: Center(
                                        child: Text(
                                          p.name.isEmpty
                                              ? '?'
                                              : p.name[0].toUpperCase(),
                                        ),
                                      ),
                                    )
                                  : NetImage(p.imageUrl),
                            ),
                          ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.organizedBy, style: theme.textTheme.labelSmall),
                Wrap(
                  children: [
                    for (var i = 0; i < people.length; i++) ...[
                      if (i > 0) const Text(', '),
                      InkWell(
                        onTap: people[i].href == null
                            ? null
                            : () => context.push(people[i].href!),
                        child: Text(
                          people[i].name,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
