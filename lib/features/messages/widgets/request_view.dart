import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/report_dialog.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_profile.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/stranger_dms.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/dialogs.dart';

/// A message request, in place of the thread (`RequestBanner` upstream):
/// who wants to write, what they wrote first, what is known about them, and
/// Acceptér · Afvis · Anmeld. Neither answer tells the sender.
class RequestView extends StatefulWidget {
  const RequestView({
    super.key,
    required this.conversation,
    required this.messages,
    required this.onAccepted,
    required this.onDeclined,
    required this.onReported,
  });

  final Conversation conversation;
  final List<Message> messages;
  final ValueChanged<Conversation> onAccepted;
  final VoidCallback onDeclined;
  final ValueChanged<bool> onReported;

  @override
  State<RequestView> createState() => _RequestViewState();
}

class _RequestViewState extends State<RequestView> {
  bool _accepting = false;
  bool _declining = false;
  String? _error;

  Conversation get c => widget.conversation;

  Future<void> _accept() async {
    final t = DmsMessages.of(context);
    setState(() {
      _accepting = true;
      _error = null;
    });
    try {
      final updated = await AppScope.api(context).acceptRequest(c.id);
      if (mounted) widget.onAccepted(updated);
    } catch (_) {
      if (mounted) setState(() => _error = t.acceptFailed);
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  Future<void> _decline() async {
    final t = DmsMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.declineConfirm,
      confirmLabel: t.decline,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _declining = true;
      _error = null;
    });
    try {
      await AppScope.api(context).declineRequest(c.id);
      if (mounted) widget.onDeclined();
    } catch (_) {
      if (mounted) setState(() => _error = t.declineFailed);
    } finally {
      if (mounted) setState(() => _declining = false);
    }
  }

  Future<void> _report(int userId) async {
    final result = await showReportPersonDialog(
      context,
      conversationId: c.id,
      userId: userId,
      defaultBlock: true,
    );
    if (result != null && mounted) widget.onReported(result.blocked);
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    final theme = Theme.of(context);
    final sender = requestSender(c);
    final senderName = personName(sender, t);
    final regular = widget.messages.where((m) => m.kind == 'regular').toList();
    final opening = regular.isEmpty ? null : regular.first;
    final preview = opening == null
        ? ''
        : opening.plainText.isNotEmpty
        ? opening.plainText
        : opening.attachments.isNotEmpty
        ? msgText(t.attachmentKind(opening.attachments.first.kind))
        : '';
    final context_ = c.senderContext;

    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: readablePadding(
          constraints.maxWidth,
          vertical: 24,
        ).add(const EdgeInsets.symmetric(horizontal: 16)),
        children: [
          msgWidget(
            t.requestFrom(RichSpan.bold(senderName), c.isGroup),
            style: theme.textTheme.titleMedium,
          ),
          if (opening != null) ...[
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(preview, maxLines: 6, overflow: TextOverflow.ellipsis),
                    if (regular.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          t.moreWaiting(regular.length - 1),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (context_ != null)
            _SenderFacts(facts: context_)
          else
            SharedGroupChips(groups: c.sharedGroups),
          const SizedBox(height: 12),
          Text(
            t.requestNotTold(firstName(senderName)),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: c.canDo('accept') && !_accepting && !_declining
                    ? _accept
                    : null,
                child: Text(_accepting ? t.accepting : t.accept),
              ),
              OutlinedButton(
                onPressed: c.canDo('decline') && !_accepting && !_declining
                    ? _decline
                    : null,
                child: Text(_declining ? t.declining : t.decline),
              ),
              if (c.canDo('report') && sender != null)
                TextButton(
                  onPressed: () => _report(sender.id),
                  child: Text(t.report),
                ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}

/// What is known about a sender who shares no group (`SenderFacts`).
class _SenderFacts extends StatelessWidget {
  const _SenderFacts({required this.facts});

  final SenderContext facts;

  @override
  Widget build(BuildContext context) {
    final t = StrangerDmsMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final tp = CProfileMessages.of(context);
    final tag = appLocaleOf(context).intlTag;
    final since = facts.memberSince;
    final eventId = facts.eventId;
    final eventTitle = facts.eventTitle ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          facts.mitIdVerified
              ? t.mitIdVerified
              : facts.thetaVerified
              ? tg.verifiedByTheta
              : t.notMitIdVerified,
        ),
        Text(t.noGroupsInCommon),
        if (since != null)
          Text(tp.memberSince(DateFormat('MMMM y', tag).format(since))),
        if (eventId != null)
          InkWell(
            onTap: () => context.push('/begivenheder/$eventId'),
            child: Text(
              facts.eventRelation == 'organizer'
                  ? t.organizerOf(eventTitle)
                  : t.askedToJoin(eventTitle),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
      ],
    );
  }
}

/// The groups both share, as chips (`SharedGroupChips`).
class SharedGroupChips extends StatelessWidget {
  const SharedGroupChips({super.key, required this.groups, this.max});

  final List<TenuredGroup> groups;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    if (groups.isEmpty) {
      return Text(
        t.noSharedGroups,
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    final shown = max == null ? groups : groups.take(max!).toList();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final g in shown)
          Tooltip(
            message: t.bothMembersOfGroup(g.group.name),
            child: Chip(
              visualDensity: VisualDensity.compact,
              avatar: const Icon(Icons.group_outlined, size: 14),
              label: Text(g.group.name),
            ),
          ),
        if (max != null && groups.length > max!)
          Text(
            '+${groups.length - max!}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
      ],
    );
  }
}
