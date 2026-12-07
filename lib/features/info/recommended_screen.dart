import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/info/info_api.dart';
import 'package:priota/features/info/models.dart';
import 'package:priota/features/info/widgets.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/recommended.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';

/// `/om/anbefalet`: Udforsk grupper's default order, explained
/// (RecommendedExplainer.tsx upstream). Every number comes from `/meta`
/// (`policy.groupRank.weights`); without them nothing can be said.
class RecommendedScreen extends StatefulWidget {
  const RecommendedScreen({super.key});

  @override
  State<RecommendedScreen> createState() => _RecommendedScreenState();
}

class _RecommendedScreenState extends State<RecommendedScreen> {
  late Future<PlatformInfo> _meta = _load();

  /// A retry's future fails before the builder listens: marked handled here,
  /// the builder still gets the error.
  Future<PlatformInfo> _load() =>
      AppScope.api(context).platformInfo()..ignore();

  @override
  Widget build(BuildContext context) {
    final t = RecommendedMessages.of(context);
    return InfoPage(
      title: t.title,
      children: [
        FutureBuilder<PlatformInfo>(
          future: _meta,
          builder: (context, snap) {
            final weights = snap.data?.rankWeights;
            if (weights != null) return _body(context, t, weights);
            if (snap.hasError || snap.hasData) {
              // A failed read, or an older server without the numbers.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.loadFailed),
                  TextButton(
                    onPressed: () => setState(() {
                      _meta = _load();
                    }),
                    child: Text(CommonMessages.of(context).tryAgain),
                  ),
                ],
              );
            }
            return const LoadingView();
          },
        ),
      ],
    );
  }

  Widget _body(
    BuildContext context,
    RecommendedMessages t,
    Map<String, num> w,
  ) {
    final fmt = NumberFormat.decimalPattern(appLocaleOf(context).intlTag);
    String n(String key) => fmt.format(w[key] ?? 0);
    final theme = Theme.of(context);
    Widget section(String heading, List<String> items) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          for (final i in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 18, child: Text('•')),
                  Expanded(child: Text(i)),
                ],
              ),
            ),
        ],
      ),
    );
    return InfoBox(
      children: [
        Text(t.intro),
        section(t.liftsHeading, [
          t.liftActive(n('windowDays')),
          t.liftJoins(n('windowDays')),
          t.liftNear,
          t.liftKnown(n('knownGroupMaxMembers')),
        ]),
        section(t.lowersHeading, [
          t.lowerFew,
          t.lowerSubgroup,
          t.lowerDormant(n('dormantDays')),
        ]),
        section(t.goodToKnowHeading, [
          t.neverHidden,
          t.privateSame,
          t.ownLast,
          t.search,
          t.signedOut,
        ]),
        // Folded: the formula is for the curious. Its typeset form is on
        // the web; the explanation of it is here.
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(t.formulaSummary),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.formulaLog),
            const SizedBox(height: 8),
            Text(t.formulaEnd),
            TextButton.icon(
              onPressed: () => openLink(thetaWebUrl('/om/anbefalet')),
              icon: const Icon(Icons.open_in_new),
              label: Text(SettingsAppMessages.of(context).openOnWeb),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(t.factorsHeading, style: theme.textTheme.titleMedium),
        Text(t.factorsIntro),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {1: IntrinsicColumnWidth()},
          children: [
            TableRow(
              children: [
                Text(t.factor, style: theme.textTheme.labelMedium),
                Text(t.value, style: theme.textTheme.labelMedium),
              ],
            ),
            for (final e in w.entries)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.weight(e.key)),
                        Text(e.key, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(fmt.format(e.value), textAlign: TextAlign.end),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
