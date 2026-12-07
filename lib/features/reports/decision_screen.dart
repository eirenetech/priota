import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/app/links.dart';
import 'package:priota/app/nav.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/reports/models.dart';
import 'package:priota/features/reports/reports_api.dart';
import 'package:priota/features/reports/widgets.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/decisions.dart';
import 'package:priota/l10n/theta/illegal_report.dart';
import 'package:priota/ui/states.dart';

/// `/afgoerelser/{id}`: why your content was removed (DecisionClient.tsx
/// upstream). Everything comes off the `postRejected` notification [id].
class DecisionScreen extends StatefulWidget {
  const DecisionScreen({super.key, required this.id});

  final String id;

  @override
  State<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends State<DecisionScreen> {
  late final Future<Decision?> _decision = _load();

  Future<Decision?> _load() async {
    final id = RegExp(r'^\d+$').hasMatch(widget.id)
        ? int.parse(widget.id)
        : null;
    if (id == null) return null;
    try {
      return Decision(await AppScope.api(context).notificationById(id));
    } catch (_) {
      // Gone, not theirs, or unreachable: the page says it cannot be found.
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DecisionsMessages.of(context);
    return FutureBuilder<Decision?>(
      future: _decision,
      builder: (context, snap) {
        final done = snap.connectionState == ConnectionState.done;
        final d = snap.data;
        final heading = d == null ? t.title : _heading(t, d);
        return Scaffold(
          appBar: AppBar(
            title: Text(heading),
            leading: BackButton(
              onPressed: () => leaveTaskPage(context, '/notifikationer'),
            ),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) => ListView(
              padding:
                  readablePadding(constraints.maxWidth, vertical: 16) +
                  const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (!done)
                  Semantics(
                    label: t.loadingDecision,
                    child: const LoadingView(),
                  )
                else if (d == null)
                  Card(
                    child: ListTile(
                      title: Text(t.notFound),
                      subtitle: Text(t.notFoundHint),
                    ),
                  )
                else
                  _DecisionCard(decision: d, heading: heading),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The same three-way split as the bell's sentence, in the same words.
  static String _heading(DecisionsMessages t, Decision d) => d.byTheta
      ? t.thetaHeading(d.isComment, d.removal == 'deleted')
      : t.heading(
          d.isComment,
          d.removal == 'hidden' || d.removal == 'deleted' ? d.removal : null,
        );
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({required this.decision, required this.heading});

  final Decision decision;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final t = DecisionsMessages.of(context);
    final ti = IllegalReportMessages.of(context);
    final theme = Theme.of(context);
    final d = decision;
    final n = d.notification;
    final group = n.group;
    final label = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final when = DateFormat.yMMMd(
      appLocaleOf(context).intlTag,
    ).add_Hm().format(n.createdAt);
    final contextHref = d.contextHref;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(heading, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (group != null) ...[
                  MsgText(
                    t.inGroup(
                      RichSpan.link(group.name, '/grupper/${group.slug}'),
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(' · ', style: theme.textTheme.bodySmall),
                ],
                Text(when, style: theme.textTheme.bodySmall),
              ],
            ),
            const Divider(height: 32),
            if (n.excerpt != null && n.excerpt!.isNotEmpty) ...[
              Text(t.removedContent, style: label),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: theme.colorScheme.outline,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(n.excerpt!),
              ),
              const SizedBox(height: 16),
            ],
            Text(t.reason, style: label),
            const SizedBox(height: 4),
            if (d.byTheta) ...[
              Text(
                t.thetaReason(ti.category(d.category)),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (d.reviewNote != null) NoteText(t.thetaNote(d.reviewNote!)),
            ] else ...[
              if (d.rulePosition != null && d.ruleTitle != null)
                Text(
                  t.rule(d.rulePosition!, d.ruleTitle!),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                )
              else
                Text(t.noRule),
              if (d.reviewNote != null)
                NoteText(t.moderatorNote(d.reviewNote!)),
              if (group != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => openGroup(context, group.slug),
                    child: Text(t.seeRules),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            // The way forward: the author is not shown a dead end.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                d.byTheta ? t.thetaWayForward : t.rephrase(d.isComment),
              ),
            ),
            const SizedBox(height: 12),
            if (contextHref != null)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => openHref(context, contextHref),
                child: Text(t.seeInThread(d.isComment)),
              )
            else
              NoteText(t.gone(d.isComment, d.removal == 'deleted')),
          ],
        ),
      ),
    );
  }
}
