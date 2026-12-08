// The feed's right column (upstream FeedAside): a tip of the day and the
// feedback card. The web's "Ændringer" chip reads Theta's changelog file on
// its own server; there is no API for it, so it is left out here.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/l10n/theta/c_feed.dart';
import 'package:priota/l10n/theta/tips.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/skin_parts.dart';

/// Upstream `tipOfTheDay`: the day number in Copenhagen, modulo [count].
/// (Copenhagen is UTC+1 or +2; the date there is taken from UTC+1, which
/// differs only in the hour after midnight in summer.)
int tipOfTheDay(int count, [DateTime? now]) {
  if (count <= 0) return 0;
  final t = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 1));
  final days =
      DateTime.utc(t.year, t.month, t.day).millisecondsSinceEpoch ~/ 86400000;
  return ((days % count) + count) % count;
}

/// The tips as a list: `tips.tips()` returns `string[]` upstream (until it
/// is ported it returns one placeholder string).
List<String> tipsList(BuildContext context) {
  final Object raw = TipsMessages.of(context).tips();
  if (raw is List) return [for (final t in raw) '$t'];
  return ['$raw'];
}

class FeedAside extends StatefulWidget {
  const FeedAside({super.key});

  @override
  State<FeedAside> createState() => _FeedAsideState();
}

class _FeedAsideState extends State<FeedAside> {
  int? _index;

  @override
  Widget build(BuildContext context) {
    final m = CFeedMessages.of(context);
    final theme = Theme.of(context);
    final heading = context.skin.isClassic
        ? theme.textTheme.titleSmall
        : skinSectionStyle(context, size: 16);
    final tips = tipsList(context);
    final i = (_index ?? tipOfTheDay(tips.length)) % tips.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkinCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(m.tipsChip, style: heading),
                ),
                const SizedBox(height: 8),
                Text(tips[i]),
                if (tips.length > 1)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => setState(() => _index = i + 1),
                      child: Text(m.nextTip),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SkinCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.feedbackHeading, style: heading),
                const SizedBox(height: 4),
                Text(m.feedbackBody),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.push('/feedback'),
                  child: Text(m.sendFeedback),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
