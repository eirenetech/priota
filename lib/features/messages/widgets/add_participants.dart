import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/participant_picker.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/l10n/theta/group_share.dart';
import 'package:priota/ui/dialogs.dart';

/// Whether "Tilføj deltagere" is offered: people, or the link.
bool canAddAnyone(Conversation c) =>
    c.canDo('addParticipants') || c.canDo('inviteLink');

/// People and the invite link, in one dialog (`AddParticipantsDialog`).
/// Returns the conversation as the server answers it after an add.
Future<Conversation?> showAddParticipants(
  BuildContext context,
  Conversation c, {
  bool linkAtOnce = false,
  String? closeLabel,
}) => showDialog<Conversation>(
  context: context,
  builder: (_) => AddParticipantsDialog(
    conversation: c,
    linkAtOnce: linkAtOnce,
    closeLabel: closeLabel,
  ),
);

class AddParticipantsDialog extends StatefulWidget {
  const AddParticipantsDialog({
    super.key,
    required this.conversation,
    this.linkAtOnce = false,
    this.closeLabel,
  });

  final Conversation conversation;
  final bool linkAtOnce;
  final String? closeLabel;

  @override
  State<AddParticipantsDialog> createState() => _AddParticipantsDialogState();
}

class _AddParticipantsDialogState extends State<AddParticipantsDialog> {
  List<UserSummary> _picked = [];
  String? _addError;
  bool _confirming = false;
  bool _adding = false;
  List<String> _requested = const [];

  Conversation get c => widget.conversation;

  Future<void> _confirm() async {
    setState(() {
      _addError = null;
      _confirming = true;
      _requested = const [];
    });
    final api = AppScope.api(context);
    final td = DmsMessages.of(context);
    final names = <String>[];
    for (final u in _picked) {
      try {
        final m = await api.userMessaging(u.id);
        if (m.firstMessageIsRequest) names.add(personName(u, td));
      } catch (_) {}
    }
    if (mounted) setState(() => _requested = names);
  }

  Future<void> _add() async {
    setState(() => _adding = true);
    try {
      final updated = await AppScope.api(
        context,
      ).addParticipants(c.id, _picked.map((u) => u.id).toList());
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _adding = false;
        _confirming = false;
        _addError = e.status < 500
            ? e.message
            : DmsMenuMessages.of(context).addFailed;
      });
    }
  }

  void _newGroupInstead() {
    final others = otherParticipants(c.participants).where((u) => !u.isBot);
    final ids = [...others.map((u) => u.id), ..._picked.map((u) => u.id)];
    Navigator.pop(context);
    context.push('/beskeder/ny?til-ids=${ids.join(',')}');
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsMenuMessages.of(context);
    final ti = DmInviteMessages.of(context);
    final tc = CommonMessages.of(context);
    final td = DmsMessages.of(context);
    final others = otherParticipants(c.participants);

    if (_confirming) {
      final names = _picked.map((u) => personName(u, td)).toList();
      return AlertDialog(
        title: Text(t.addSeesHistory(names)),
        content: _requested.isEmpty ? null : Text(t.addAsRequest(_requested)),
        actions: [
          TextButton(
            onPressed: _adding ? null : () => Navigator.pop(context),
            child: Text(tc.cancel),
          ),
          OutlinedButton(
            onPressed: _adding ? null : _newGroupInstead,
            child: Text(t.newGroupChatInstead),
          ),
          FilledButton(
            onPressed: _adding ? null : _add,
            child: Text(_adding ? t.adding : t.addAnyway),
          ),
        ],
      );
    }

    final canPick = c.canDo('addParticipants');
    final canLink = c.canDo('inviteLink');
    final linkWith =
        !c.isGroup &&
            !c.isSelfConversation &&
            canPick &&
            !canLink &&
            others.length == 1
        ? others.first
        : null;
    final hasLinkPart = canLink || linkWith != null;
    final linkOnly = widget.linkAtOnce && canLink;
    final showPicker = canPick && !linkOnly;
    final wayOut = widget.closeLabel ?? (linkOnly ? ti.goToConversation : null);
    final room = kMaxParticipants - c.participantCount;
    final titleStyle = Theme.of(context).textTheme.titleSmall;

    return AlertDialog(
      title: Text(t.addParticipants),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canLink) ...[
                Text(ti.shareLink, style: titleStyle),
                const SizedBox(height: 4),
                Text(ti.shareLinkIntro),
                const SizedBox(height: 8),
                InviteLinkSection(
                  conversationId: c.id,
                  createAtOnce: widget.linkAtOnce,
                ),
                const SizedBox(height: 16),
              ],
              if (linkWith != null) ...[
                Text(ti.shareLink, style: titleStyle),
                const SizedBox(height: 4),
                _StartGroupWithLink(other: linkWith),
                const SizedBox(height: 16),
              ],
              if (showPicker) ...[
                if (hasLinkPart) Text(ti.addPeopleOnTheta, style: titleStyle),
                const SizedBox(height: 8),
                ParticipantPicker(
                  value: _picked,
                  onChanged: (v) => setState(() => _picked = v),
                  excludeIds: c.participants.map((p) => p.user.id).toList(),
                  maxOthers: room < 0 ? 0 : room,
                  autofocus: !hasLinkPart,
                ),
                if (_addError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _addError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final g in c.sharedGroups.where(
                      (g) => g.members.length == others.length,
                    ))
                      _PickGroup(
                        group: g.group,
                        excluded: {
                          ...c.participants.map((p) => p.user.id),
                          ..._picked.map((u) => u.id),
                        },
                        room: room - _picked.length,
                        onPick: (users) =>
                            setState(() => _picked = [..._picked, ...users]),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (wayOut != null || !showPicker)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(wayOut ?? tc.close),
          )
        else
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tc.cancel),
          ),
        if (showPicker)
          FilledButton(
            onPressed: _picked.isEmpty ? null : _confirm,
            child: Text(tc.add),
          ),
      ],
    );
  }
}

/// "Vælg alle fra `gruppe`": a group the whole room shares.
class _PickGroup extends StatefulWidget {
  const _PickGroup({
    required this.group,
    required this.excluded,
    required this.room,
    required this.onPick,
  });

  final GroupSummary group;
  final Set<int> excluded;
  final int room;
  final ValueChanged<List<UserSummary>> onPick;

  @override
  State<_PickGroup> createState() => _PickGroupState();
}

class _PickGroupState extends State<_PickGroup> {
  List<UserSummary>? _members;
  bool _complete = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final page = await AppScope.api(
          context,
        ).groupRecipients(widget.group.slug);
        if (!mounted) return;
        setState(() {
          _members = page.items
              .map((r) => r.user)
              .where((u) => !u.isBot)
              .toList();
          _complete = !page.hasMore;
        });
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final members = _members;
    if (members == null || !_complete) return const SizedBox.shrink();
    final addable = members
        .where((u) => !widget.excluded.contains(u.id))
        .toList();
    if (addable.isEmpty || addable.length > widget.room) {
      return const SizedBox.shrink();
    }
    return TextButton(
      onPressed: () => widget.onPick(addable),
      child: Text(DmsMenuMessages.of(context).selectAllFrom(widget.group.name)),
    );
  }
}

/// A 1:1 shares a link by starting a group beside it (OSO-1713).
class _StartGroupWithLink extends StatefulWidget {
  const _StartGroupWithLink({required this.other});

  final UserSummary other;

  @override
  State<_StartGroupWithLink> createState() => _StartGroupWithLinkState();
}

class _StartGroupWithLinkState extends State<_StartGroupWithLink> {
  bool _busy = false;
  String? _error;

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final made = await AppScope.api(context).startConversation(
        recipientUserIds: [widget.other.id],
        startAsGroup: true,
      );
      if (!mounted) return;
      final router = GoRouter.of(context);
      Navigator.pop(context);
      router.push('/beskeder/om/${made.id}');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.status < 500
            ? e.message
            : DmInviteMessages.of(context).newGroupFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ti = DmInviteMessages.of(context);
    final td = DmsMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(ti.linkStartsNewChat(firstName(personName(widget.other, td)))),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _busy ? null : _start,
          child: Text(_busy ? ti.newGroupCreating : ti.shareLink),
        ),
      ],
    );
  }
}

/// The conversation's invite link: shown, copied, replaced
/// (`ConversationInviteLink` upstream). No QR code yet in Priota.
class InviteLinkSection extends StatefulWidget {
  const InviteLinkSection({
    super.key,
    required this.conversationId,
    this.createAtOnce = false,
    this.canRevoke = false,
  });

  final int conversationId;
  final bool createAtOnce;

  /// Offer "Slå invitationslinket fra".
  final bool canRevoke;

  @override
  State<InviteLinkSection> createState() => _InviteLinkSectionState();
}

class _InviteLinkSectionState extends State<InviteLinkSection> {
  ShownInviteLink? _link;
  bool _loading = true;
  bool _failed = false;
  bool _madeNew = false;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _load(make: widget.createAtOnce),
    );
  }

  Future<void> _load({bool make = false, bool replace = false}) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final link = await AppScope.api(
        context,
      ).inviteLink(widget.conversationId, make: make, replace: replace);
      if (!mounted) return;
      setState(() {
        _link = link;
        _loading = false;
        _madeNew = replace;
        _copied = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _revoke() async {
    final ti = DmInviteMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: ti.revokeTitle,
      body: ti.revokeBody,
      confirmLabel: ti.revokeLink,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await AppScope.api(context).revokeInviteLink(widget.conversationId);
      if (!mounted) return;
      setState(() => _link = null);
      showToast(context, ti.revoked);
    } catch (_) {
      if (mounted) showToast(context, ti.revokeFailed);
    }
  }

  Future<void> _replace() async {
    final ti = DmInviteMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: ti.newLinkTitle,
      body: ti.newLinkBody,
      confirmLabel: ti.newLink,
    );
    if (ok && mounted) await _load(make: true, replace: true);
  }

  @override
  Widget build(BuildContext context) {
    final ti = DmInviteMessages.of(context);
    final ts = GroupShareMessages.of(context);
    if (_loading) return Text(ts.fetchingLink);
    if (_failed) {
      return Row(
        children: [
          Expanded(child: Text(ts.linkFailed)),
          TextButton(onPressed: () => _load(), child: Text(ts.retry)),
        ],
      );
    }
    final link = _link;
    if (link == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed: () => _load(make: true),
          child: Text(ti.shareLink),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: ti.linkLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                child: SelectableText(link.url, maxLines: 1),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: link.url));
                if (mounted) setState(() => _copied = true);
              },
              child: Text(_copied ? ts.copied : ts.copy),
            ),
          ],
        ),
        if (_madeNew)
          Text(ti.newLinkMade)
        else if (link.joinCount > 0)
          Text(ti.joinCount(link.joinCount)),
        Wrap(
          spacing: 8,
          children: [
            if (!widget.createAtOnce)
              TextButton(onPressed: _replace, child: Text(ti.newLink)),
            if (widget.canRevoke)
              TextButton(onPressed: _revoke, child: Text(ti.revokeLink)),
          ],
        ),
      ],
    );
  }
}
