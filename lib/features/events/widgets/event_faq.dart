import 'package:material_ui/material_ui.dart';

import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/event_faq.dart';
import 'package:priota/ui/rich_content.dart';

/// An event's FAQ (`EventFaq`): each question folds its answer out under it.
/// The caller leaves it out when the list is empty.
class EventFaqView extends StatelessWidget {
  const EventFaqView({super.key, required this.faq});

  final List<EventFaqItem> faq;

  @override
  Widget build(BuildContext context) {
    final t = EventFaqMessages.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(t.heading, style: theme.textTheme.titleMedium),
        ),
        for (final item in faq)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text(item.question, style: theme.textTheme.titleSmall),
            children: [
              BodyBlocksView(
                blocks: item.answerBlocks,
                fallbackText: item.answer,
              ),
            ],
          ),
      ],
    );
  }
}
